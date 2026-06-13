#!/bin/bash

# =========================
# NPPROJECT - CLI Generator
# =========================

# Show usage/help message
usage() {
    echo -e "
\x1b[1;36mNPPROJECT - Project Generator CLI\x1b[0m

\x1b[1mUsage:\x1b[0m
    npproject [options]

\x1b[1mOptions:\x1b[0m
    -n, --name <name>         Project name (default: my-project)
    -d, --directory <path>    Target directory (default: current directory)
    -h, --help                Show this help message

\x1b[1mExamples:\x1b[0m
    npproject
    npproject -n blog
    npproject -n blog -d ~/Desktop

\x1b[1mProject types:\x1b[0m
    1) Vanilla JS
    2) React JS (Vite)
    3) Next.js
    4) Django
"
}

# Show banner
figlet NPPROJECT

# Available project templates
projects=("Vanilla JS" "React JS" "Next JS" "Django")

# Default values
NAME="my-project"
DIR="$(pwd)"

# Colors
GREEN="\e[32m"
RED="\e[31m"
NC="\e[0m"

# Print project list
apps() {
    for ((i=0;i<${#projects[@]};i++)); do 
        echo -e "\x1b[34m$((i+1))) ${projects[$i]}\x1b[0m"
    done
}

# Parse CLI arguments
while (( $# > 0 )); do
    case "$1" in
        -n|--name)
            NAME="$2"
            shift 2
            ;;
        -d|--directory)
            DIR="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Check dependency: figlet
if ! command -v figlet &> /dev/null; then
    echo -e "${RED}Please install figlet and try again.${NC}"
    exit 1
fi

# Show menu
echo -e "\x1b[33mProjects:\n"
apps

echo
read -p "Please choose a number: " choice

# Main project dispatcher
generate() {
    PROJECT_PATH="$DIR/$NAME"

    echo "Created: $PROJECT_PATH"

    case "$choice" in 
        1)
            vanilla
            ;;
        2) 
            react
            ;;
        3) 
            next
            ;;
        4) 
            django
            ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            exit 1
            ;;
    esac
}

# =========================
# Vanilla JS template
# =========================
vanilla() {
    mkdir -p "$PROJECT_PATH/css" "$PROJECT_PATH/js" "$PROJECT_PATH/assets"

    cat > "$PROJECT_PATH/index.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>$NAME</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

<script src="js/app.js"></script>
</body>
</html>
EOF

    touch "$PROJECT_PATH/css/style.css"
    touch "$PROJECT_PATH/js/app.js"
    touch "$PROJECT_PATH/README.md"

    echo -e "${GREEN}[+] Vanilla JS project created successfully.${NC}"
}

# =========================
# React (Vite) template
# =========================
react() {
    if command -v node &> /dev/null && command -v npm &> /dev/null; then
        echo -e "${GREEN}[+] Node and npm are installed.${NC}"

        cd "$DIR" || exit 1
        npx create-vite@latest "$NAME" --template react
    else
        echo -e "${RED}[-] Node.js and npm are required.${NC}"
        exit 1
    fi
}

# =========================
# Next.js template
# =========================
next() {
    if command -v node &> /dev/null && command -v npm &> /dev/null; then
        echo -e "${GREEN}[+] Node and npm are installed.${NC}"

        cd "$DIR" || exit 1
        npx create-next-app@latest "$NAME"
    else
        echo -e "${RED}[-] Node.js and npm are required.${NC}"
        exit 1
    fi
}

# =========================
# Django template
# =========================
django() {
    if ! command -v python3 &> /dev/null; then
        echo -e "${RED}[-] Python3 is required.${NC}"
        exit 1
    fi

    echo -e "${GREEN}[+] Creating Django project...${NC}"

    cd "$DIR" || exit 1

    mkdir -p "$NAME"
    cd "$NAME" || exit 1

    # Create virtual environment
    python3 -m venv venv

    # Activate venv
    source venv/bin/activate

    # Install Django inside venv
    pip install django

    # Verify installation
    if ! command -v django-admin &> /dev/null; then
        echo -e "${RED}[-] Django installation failed.${NC}"
        exit 1
    fi

    # Create project
    django-admin startproject core .

    echo -e "${GREEN}[+] Django project created successfully.${NC}"
}

# =========================
# Validation + run
# =========================
if [[ "$choice" =~ ^[1-4]$ ]]; then 
    echo -e "\n\x1b[32mGenerating project...\x1b[0m"
    generate
else 
    echo -e "\n\x1b[31mSelect a valid number.\x1b[0m"
    exit 1
fi