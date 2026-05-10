#!/bin/bash
set -e

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "❌ Error: Missing parameters."
    echo "💡 Usage: ./get_sdk.sh <vendor> <family> (e.g., ./get_sdk.sh stm32 wb)"
    exit 1
fi

VENDOR=$(echo "$1" | tr '[:upper:]' '[:lower:]')
FAMILY=$(echo "$2" | tr '[:upper:]' '[:lower:]')

case $VENDOR in
    stm32)
        REPO_URL="https://github.com/STMicroelectronics/stm32cube${FAMILY}.git"
        TARGET_DIR="lib/third_party/stm32cube${FAMILY}"
        ;;
    wch)
        # Exemplo para WCH (ajustar conforme repositório real)
        REPO_URL="https://github.com/openwch/ch32v307.git"
        TARGET_DIR="lib/third_party/ch32v${FAMILY}"
        ;;
    nordic)
        # Exemplo para Nordic
        REPO_URL="https://github.com/NordicSemiconductor/nrfx.git"
        TARGET_DIR="lib/third_party/nrf5_sdk"
        ;;
    *)
        echo "❌ Vendor '$VENDOR' not supported yet."
        exit 1
        ;;
esac

PROJECT_ROOT="$(git rev-parse --show-toplevel)"

cd "$PROJECT_ROOT"

# ==============================================================================
# 1. INIT REPOSITORY
# ==============================================================================
if [ ! -d "$TARGET_DIR" ] || ! git -C "$TARGET_DIR" rev-parse HEAD >/dev/null 2>&1; then
    echo "🧹 Preparing clean environment for $VENDOR $FAMILY..."
    
    mkdir -p ".git/modules/$(dirname "$TARGET_DIR")"

    git submodule deinit -f "$TARGET_DIR" 2>/dev/null || true
    rm -rf ".git/modules/$TARGET_DIR" "$TARGET_DIR"
    
    echo "📦 Fetching repository data from $REPO_URL..."
    
    git clone --depth 1 --no-checkout --separate-git-dir ".git/modules/$TARGET_DIR" "$REPO_URL" "$TARGET_DIR"
    
    git config -f .gitmodules "submodule.$TARGET_DIR.path" "$TARGET_DIR"
    git config -f .gitmodules "submodule.$TARGET_DIR.url" "$REPO_URL"
    git add .gitmodules "$TARGET_DIR" 2>/dev/null || true
fi

# ==============================================================================
# 2. DYNAMIC MAPPING
# ==============================================================================
cd "$TARGET_DIR"
mapfile -t DIRS < <(git ls-tree -d --name-only HEAD)
mapfile -t FILES < <(git ls-tree HEAD | awk '$2 == "blob" {print $4}')
cd "$PROJECT_ROOT"

ITEMS=("${DIRS[@]}" "${FILES[@]}")
NUM_DIRS=${#DIRS[@]}
TOTAL_ITEMS=${#ITEMS[@]}

declare -a STATE
for i in "${!ITEMS[@]}"; do
    # Default selection: common SDK folders
    if [[ "${ITEMS[$i]}" == "Drivers" ]] || [[ "${ITEMS[$i]}" == "modules" ]] || [[ "${ITEMS[$i]}" == "Core" ]]; then
        STATE[$i]=1
    else
        STATE[$i]=0
    fi
done

# ==============================================================================
# 3. INTERACTIVE TERMINAL UI (Simplified for brevity in this example)
# ==============================================================================
# ... (Manter a mesma lógica de UI do script original, mas adaptada para múltiplos itens)
# Para fins de demonstração, vamos apenas aplicar a seleção padrão se não for interativo
# ou manter o loop original.

CURSOR=0
MAX_ROWS=$((TOTAL_ITEMS + 2))

tput civis
trap "tput cnorm" EXIT
set +e

draw_menu() {
    clear
    echo "========================================================="
    echo "📂 $VENDOR $FAMILY MODULE MANAGER"
    echo "========================================================="
    echo "Navigate: [↑/↓] | Toggle: [SPACE] | Confirm: [ENTER]"
    echo ""
    
    for i in "${!ITEMS[@]}"; do
        local prefix="  "
        local box="[ ]"
        local icon="📄"
        local color="\033[0;37m"

        [[ $i -eq $CURSOR ]] && prefix="> "
        [[ ${STATE[$i]} -eq 1 ]] && box="[x]"
        
        if [ $i -lt $NUM_DIRS ]; then
            icon="📂"
            color="\033[0;36m"
        fi
        
        [[ $i -eq $CURSOR ]] && color="\033[1;32m"

        echo -e "${color}${prefix}${box} ${icon} ${ITEMS[$i]}\033[0m"
    done

    echo ""
    local del_color="\033[0m"
    local app_color="\033[0m"
    local p_del="  "
    local p_app="  "

    [[ $CURSOR -eq $TOTAL_ITEMS ]] && del_color="\033[1;31m" && p_del="> "
    [[ $CURSOR -eq $((TOTAL_ITEMS + 1)) ]] && app_color="\033[1;32m" && p_app="> "

    echo -e "${del_color}${p_del}🗑️  DELETE ALL\033[0m"
    echo -e "${app_color}${p_app}✅ APPLY SELECTION\033[0m"
    echo "========================================================="
}

ACTION=""

while true; do
    draw_menu
    read -rsn1 key
    
    if [[ $key == $'\x1b' ]]; then
        read -rsn2 key2
        [[ $key2 == '[A' ]] && ((CURSOR--))
        [[ $key2 == '[B' ]] && ((CURSOR++))
        [[ $CURSOR -lt 0 ]] && CURSOR=$((MAX_ROWS - 1))
        [[ $CURSOR -ge $MAX_ROWS ]] && CURSOR=0
    elif [[ $key == ' ' && $CURSOR -lt $TOTAL_ITEMS ]]; then
        STATE[$CURSOR]=$((1 - STATE[$CURSOR]))
    elif [[ $key == '' ]]; then
        if [[ $CURSOR -lt $TOTAL_ITEMS ]]; then
            STATE[$CURSOR]=$((1 - STATE[$CURSOR]))
        elif [[ $CURSOR -eq $TOTAL_ITEMS ]]; then
            ACTION="DELETE"
            break
        elif [[ $CURSOR -eq $((TOTAL_ITEMS + 1)) ]]; then
            ACTION="APPLY"
            break
        fi
    fi
done

set -e
tput cnorm
clear

# ==============================================================================
# 4. EXECUTION
# ==============================================================================
if [[ "$ACTION" == "DELETE" ]]; then
    echo "🗑️  Removing SDK entirely..."
    git submodule deinit -f "$TARGET_DIR" 2>/dev/null || true
    rm -rf ".git/modules/$TARGET_DIR" "$TARGET_DIR"
    git config --remove-section submodule.$TARGET_DIR 2>/dev/null || true
    git rm -f "$TARGET_DIR" 2>/dev/null || true
    echo "✅ Cleanup complete."
    exit 0
fi

if [[ "$ACTION" == "APPLY" ]]; then
    FILTER=""
    for i in "${!ITEMS[@]}"; do
        if [[ ${STATE[$i]} -eq 1 ]]; then
            [[ $i -lt $NUM_DIRS ]] && FILTER+=" ${ITEMS[$i]}/" || FILTER+=" ${ITEMS[$i]}"
        fi
    done

    if [[ -z "$FILTER" ]]; then
        echo "❌ No items selected. Aborting."
        exit 1
    fi

    echo "🚀 Applying strict sparse-checkout filters..."
    cd "$PROJECT_ROOT/$TARGET_DIR"
    git sparse-checkout set --no-cone $FILTER
    
    git checkout -f HEAD 2>/dev/null
    
    echo "🔗 Updating nested submodules..."
    for i in "${!ITEMS[@]}"; do
        if [[ ${STATE[$i]} -eq 1 && $i -lt $NUM_DIRS ]]; then
            git submodule update --init --recursive --depth 1 "${ITEMS[$i]}" || true
        fi
    done
    
    cd "$PROJECT_ROOT"
    echo "✅ Setup complete for $VENDOR $FAMILY!"
fi