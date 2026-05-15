import json
import os
import re
import sys
import argparse


def load_swagger(filepath):
    with open(filepath, "r") as f:
        return json.load(f)


def get_schema_example(schema, definitions=None, visited=None):
    """Recursively generates a sample value based on the schema."""
    if not schema:
        return None

    if visited is None:
        visited = set()

    if "$ref" in schema:
        ref_path = schema["$ref"].split("/")
        # ref_path is usually ["#", "components", "schemas", "SchemaName"]
        if definitions and len(ref_path) > 3:
            def_name = ref_path[-1]

            if def_name in visited:
                return "RECURSIVE_REF"

            if def_name in definitions:
                return get_schema_example(
                    definitions[def_name], definitions, visited | {def_name}
                )
        return "REF_PLACEHOLDER"

    type_ = schema.get("type")

    if type_ == "object":
        example = {}
        properties = schema.get("properties", {})
        for prop_name, prop_schema in properties.items():
            example[prop_name] = get_schema_example(prop_schema, definitions, visited)
        return example
    elif type_ == "array":
        item_schema = schema.get("items", {})
        return [get_schema_example(item_schema, definitions, visited)]
    elif type_ == "string":
        return "string_value"
    elif type_ == "integer":
        return 0
    elif type_ == "number":
        return 0.0
    elif type_ == "boolean":
        return False
    return "unknown"


def generate_curl_script(
    output_dir, operation_id, method, url, params, body_schema, definitions
):
    filename = f"{operation_id}.sh"
    filepath = os.path.join(output_dir, filename)

    # Prepare argument parsing logic
    args_parsing = []
    # curl_url_construction = f'URL="$BASE_URL{url}"' # Not used variable

    # Group parameters by type
    path_params = [p for p in params if p.get("in") == "path"]
    query_params = [p for p in params if p.get("in") == "query"]

    required_params = []

    # Generate variable defaults and parse args
    script_content = [
        "#!/bin/bash",
        "",
        "# Base URL (can be overridden via env var or --base-url argument)",
        'BASE_URL="${BASE_URL:-http://localhost:8080}"',
        "RAW_MODE=false",
        "",
        "# Default values",
    ]

    for p in path_params:
        param_name = p["name"]
        var_name = param_name.upper().replace("-", "_")
        script_content.append(f'{var_name}=""')
        args_parsing.append(f'        --{param_name}) {var_name}="$2"; shift ;;')
        if p.get("required"):
            required_params.append((param_name, var_name))

    for p in query_params:
        param_name = p["name"]
        var_name = param_name.upper().replace("-", "_")
        script_content.append(f'{var_name}=""')  # Default to empty
        args_parsing.append(f'        --{param_name}) {var_name}="$2"; shift ;;')
        if p.get("required"):
            required_params.append((param_name, var_name))

    # Body handling
    body_json = ""
    if body_schema:
        # Add body-file argument support
        # script_content[5] is '# Default values'
        # We need to append to the variable declaration section, which is after line 5
        # Let's just append to script_content as we build it
        script_content.append('BODY_FILE=""')
        args_parsing.append('        --body-file) BODY_FILE="$2"; shift ;;')

        example_body = get_schema_example(body_schema, definitions)
        body_json = json.dumps(example_body, indent=2)
        # Escape for shell
        body_json_escaped = body_json.replace('"', '"')
        script_content.append(f'BODY="{body_json_escaped}"')

    script_content.append("")
    script_content.append('while [[ "$#" -gt 0 ]]; do')
    script_content.append("    case $1 in")
    script_content.append('        --base-url) BASE_URL="$2"; shift ;;')
    script_content.append("        --raw) RAW_MODE=true ;;")
    script_content.extend(args_parsing)
    script_content.append('        *) echo "Unknown parameter: $1"; shift ;;')
    script_content.append("    esac")
    script_content.append("    shift")
    script_content.append("done")
    script_content.append("")

    # Validate required parameters
    if required_params:
        for param_name, var_name in required_params:
            script_content.append(f'if [ -z "${var_name}" ]; then')
            script_content.append(
                f'    echo "Error: Missing required parameter: --{param_name}"'
            )
            script_content.append(f"    exit 1")
            script_content.append(f"fi")
        script_content.append("")

    # Replace path params in URL
    # Start with the base URL string and replace {param} with ${PARAM}
    # Note: This simple replacement assumes param names don't conflict nicely.
    # Ideally we construct the string carefully.

    # Replace {param} with ${PARAM_VAR}
    url_template = url
    for p in path_params:
        param_name = p["name"]
        var_name = param_name.upper().replace("-", "_")
        url_template = url_template.replace(f"{{{param_name}}}", f"${{{var_name}}}")

    script_content.append(f'FULL_URL="$BASE_URL{url_template}"')

    # Append query params
    if query_params:
        script_content.append('QUERY_STRING=""')
        for i, p in enumerate(query_params):
            param_name = p["name"]
            var_name = param_name.upper().replace("-", "_")
            # Only append if not empty (simple logic)
            script_content.append(f'if [ ! -z "${var_name}" ]; then')
            script_content.append(f'    if [ -z "$QUERY_STRING" ]; then')
            script_content.append(f'        QUERY_STRING="?{param_name}=${var_name}"')
            script_content.append(f"    else")
            script_content.append(
                f'        QUERY_STRING="$QUERY_STRING&{param_name}=${var_name}"'
            )
            script_content.append(f"    fi")
            script_content.append(f"fi")
        script_content.append('FULL_URL="$FULL_URL$QUERY_STRING"')

    script_content.append("")
    script_content.append('if [ "$RAW_MODE" = true ]; then')
    script_content.append(f'    echo "Calling {method.upper()} $FULL_URL"')

    # Raw mode: verbose curl
    raw_curl_cmd = f'    curl -v -X {method.upper()} "$FULL_URL" \\'
    script_content.append(raw_curl_cmd)
    script_content.append('      -H "Content-Type: application/json" \\')
    script_content.append('      -H "Authorization: Bearer $TOKEN" \\')
    if body_json:
        script_content.append(
            '      $(if [ ! -z "$BODY_FILE" ]; then echo "-d @$BODY_FILE"; else echo "-d \\"$BODY\\""; fi)'
        )
    else:
        script_content[-1] = script_content[-1].rstrip(" \\")

    script_content.append("else")
    script_content.append("    # Structured JSON output mode")

    # Build curl command for structured mode
    struct_parts = [f'    RESPONSE=$(curl -s -X {method.upper()} "$FULL_URL"']
    struct_parts.append('-H "Content-Type: application/json"')
    struct_parts.append('-H "Authorization: Bearer $TOKEN"')
    if body_json:
        struct_parts.append(
            '$(if [ ! -z "$BODY_FILE" ]; then echo "-d @$BODY_FILE"; else echo "-d \\"$BODY\\""; fi)'
        )
    struct_parts.append('-w "\\n__STATUS__%{http_code}")')

    script_content.append("    " + " \\\n      ".join(struct_parts))
    script_content.append("")
    script_content.append("    # Extract status code and body")
    script_content.append(
        '    HTTP_CODE=$(echo "$RESPONSE" | tail -1 | sed "s/__STATUS__//")'
    )
    script_content.append('    BODY=$(echo "$RESPONSE" | sed "$ d")')
    script_content.append("")
    script_content.append("    # Output structured JSON")
    script_content.append('    echo "{"')
    script_content.append('    echo "  \\"status\\": $HTTP_CODE,"')
    script_content.append('    if [ -z "$BODY" ]; then')
    script_content.append('        echo "  \\"response\\": null"')
    script_content.append("    else")
    script_content.append('        echo "  \\"response\\": $BODY"')
    script_content.append("    fi")
    script_content.append('    echo "}"')
    script_content.append("fi")

    script_content.append("")

    with open(filepath, "w") as f:
        f.write("\n".join(script_content))

    os.chmod(filepath, 0o755)


def parse_args():
    parser = argparse.ArgumentParser(
        description="Generate curl scripts from Swagger JSON."
    )
    parser.add_argument(
        "--swagger",
        default="swagger.json",
        help="Path to the swagger.json file (default: swagger.json)",
    )
    parser.add_argument(
        "--output-dir",
        default="scripts/curls",
        help="Directory to save generated scripts (default: scripts/curls)",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    swagger_file = args.swagger
    output_dir = args.output_dir

    if not os.path.exists(swagger_file):
        print(f"Error: Swagger file '{swagger_file}' not found.")
        sys.exit(1)

    if not os.path.exists(output_dir):
        os.makedirs(output_dir)

    data = load_swagger(swagger_file)

    components = data.get("components", {})
    definitions = components.get("schemas", {})

    paths = data.get("paths", {})
    for url, path_item in paths.items():
        for method, operation in path_item.items():
            if method not in ["get", "post", "put", "delete", "patch"]:
                continue

            op_id = operation.get("operationId")
            if not op_id:
                # Create a fallback ID from method and url
                sanitized_url = re.sub(r"[^a-zA-Z0-9]", "_", url)
                op_id = f"{method}{sanitized_url}"

            params = operation.get("parameters", [])

            # Extract body schema if present
            body_schema = None
            if "requestBody" in operation:
                content = operation["requestBody"].get("content", {})
                if "application/json" in content:
                    body_schema = content["application/json"].get("schema")

            # Extract tag
            tags = operation.get("tags", [])
            tag = "Default"
            if tags:
                tag = tags[0]

            # Sanitize tag
            tag = re.sub(r"[^a-zA-Z0-9]", "_", tag)

            # Create tag-specific directory
            tag_dir = os.path.join(output_dir, tag)
            if not os.path.exists(tag_dir):
                os.makedirs(tag_dir)

            generate_curl_script(
                tag_dir, op_id, method, url, params, body_schema, definitions
            )
            print(f"Generated {tag}/{op_id}.sh")


if __name__ == "__main__":
    main()
