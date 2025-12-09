#!/bin/bash

# ==============================================================================
# SCRIPT D'ÉNUMÉRATION WEB INTERACTIF
# Description : Automatisation de Gobuster/ffuf avec sélection de Wordlists SecLists
# Auteur : StuX
# Version : 1.0 (Public Release)
# ==============================================================================

# --- COULEURS ---
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- CONFIGURATION PAR DÉFAUT ---
# Utilisation de $HOME pour que cela fonctionne chez tout le monde
DEFAULT_SECLISTS_ROOT="$HOME/SecLists-master"
DEFAULT_THREADS=20 
DEFAULT_TIMEOUT="10s"

# --- FONCTIONS UTILITAIRES ---
function print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
function print_success() { echo -e "${GREEN}[SUCCÈS]${NC} $1"; }
function print_warning() { echo -e "${YELLOW}[ATTENTION]${NC} $1"; }
function print_error() { echo -e "${RED}[ERREUR]${NC} $1" >&2; exit 1; }

# Vérification des dépendances
if ! command -v gobuster &> /dev/null && ! command -v ffuf &> /dev/null; then
    print_error "Aucun outil détecté. Veuillez installer 'gobuster' ou 'ffuf' avant de lancer ce script."
fi

# ==============================================================================
# DÉBUT DU SCRIPT
# ==============================================================================

echo -e "\n${BLUE}${BOLD}=== SCRIPT D'ÉNUMÉRATION WEB ===${NC}"

# --- 1. Saisie de l'URL ---
read -r -p "Entrez l'URL cible (ex: http://domain.com) : " TARGET_URL

# Validation basique
if [[ ! "$TARGET_URL" =~ ^http[s]?:// ]]; then
    print_error "L'URL doit impérativement commencer par http:// ou https://."
fi
# Nettoyage du slash final
TARGET_URL=${TARGET_URL%/}


# --- 2. Configuration du chemin SecLists ---
# La boucle permet de valider que le dossier existe chez l'utilisateur
while true; do
    echo -e "\n${YELLOW}--- Configuration Wordlists ---${NC}"
    # Affiche le chemin par défaut adapté à l'utilisateur courant (ex: /home/user/SecLists...)
    echo -e "Chemin par défaut : ${BOLD}$DEFAULT_SECLISTS_ROOT${NC}"
    read -r -p "Entrez le chemin racine de SecLists (ou Entrée pour le défaut) : " USER_ROOT

    # Si l'utilisateur fait Entrée, on prend le défaut. Sinon on prend sa saisie.
    CURRENT_ROOT="${USER_ROOT:-$DEFAULT_SECLISTS_ROOT}"
    
    # Expansion du tilde (~) si l'utilisateur le tape manuellement
    CURRENT_ROOT="${CURRENT_ROOT/#\~/$HOME}"
    
    if [ -d "$CURRENT_ROOT" ]; then
        SECLISTS_ROOT="$CURRENT_ROOT"
        print_success "Dossier SecLists détecté : $SECLISTS_ROOT"
        break
    else
        print_warning "Le dossier '$CURRENT_ROOT' est introuvable."
        echo "Assurez-vous d'avoir cloné SecLists (git clone https://github.com/danielmiessler/SecLists.git)"
        read -r -p "Voulez-vous réessayer ? (o/n) " RETRY
        [[ "$RETRY" != "o" ]] && print_error "Arrêt du script."
    fi
done


# --- 3. Configuration Performance ---
echo -e "\n${YELLOW}--- Configuration Performance ---${NC}"

# Threads
read -r -p "Nombre de Threads [Défaut: $DEFAULT_THREADS] : " USER_THREADS
THREADS="${USER_THREADS:-$DEFAULT_THREADS}"

# Timeout
read -r -p "Timeout (ex: 10s) [Défaut: $DEFAULT_TIMEOUT] : " USER_TIMEOUT
TIMEOUT="${USER_TIMEOUT:-$DEFAULT_TIMEOUT}"

# Auto-correction : Ajoute 's' si l'utilisateur tape juste un nombre (ex: 10 -> 10s)
if [[ "$TIMEOUT" =~ ^[0-9]+$ ]]; then
    TIMEOUT="${TIMEOUT}s"
fi


# --- 4. Sélection Type de Scan & Wordlist ---
echo -e "\n${YELLOW}--- Type de Scan ---${NC}"
SCAN_OPTIONS=("Répertoires (Web-Content)" "Sous-domaines (DNS/Vhost)")

select OPT in "${SCAN_OPTIONS[@]}"; do
    case $REPLY in
        1)
            SCAN_TYPE="1"; SCAN_NAME="dir"
            # Chemins relatifs standards de SecLists
            LABELS=("Common (Rapide & Efficace)" "Raft Small Directories (Recommandé)" "DirBuster Small (Classique)" "Big (Très complet - Lent)")
            PATHS=("Discovery/Web-Content/common.txt" "Discovery/Web-Content/raft-small-directories.txt" "Discovery/Web-Content/DirBuster/directory-list-2.3-small.txt" "Discovery/Web-Content/big.txt")
            break ;;
        2)
            SCAN_TYPE="2"; SCAN_NAME="dns"
            LABELS=("Top 5k (Rapide)" "Top 110k (Standard)" "Top 200k (Approfondi)")
            PATHS=("Discovery/DNS/subdomains-top1million-5000.txt" "Discovery/DNS/subdomains-top1million-110000.txt" "Discovery/DNS/subdomains-top1million-200000.txt")
            break ;;
        *) print_warning "Choix invalide, veuillez entrer 1 ou 2." ;;
    esac
done

echo -e "\n${YELLOW}--- Choix de la Wordlist ---${NC}"
select WL_OPT in "${LABELS[@]}"; do
    if [[ -n "$WL_OPT" ]]; then
        # Construction du chemin absolu
        WORDLIST_PATH="$SECLISTS_ROOT/${PATHS[$((REPLY-1))]}"
        
        if [ -f "$WORDLIST_PATH" ]; then
            print_success "Wordlist sélectionnée : $WORDLIST_PATH"
            break 
        else 
            print_error "Fichier introuvable : $WORDLIST_PATH\nVérifiez l'installation de SecLists."
        fi
    else
        print_warning "Option invalide."
    fi
done


# --- 5. Lancement du Scan ---
# Création d'un nom de fichier propre pour la sortie
DOMAIN_CLEAN=$(echo "$TARGET_URL" | sed -E 's/https?:\/\///' | sed 's/[\/:]/_/g')
OUTPUT_FILE="scan_${SCAN_NAME}_${DOMAIN_CLEAN}_$(date +%Y%m%d_%H%M).txt"

echo -e "\n${BLUE}${BOLD}--- LANCEMENT DU SCAN ---${NC}"
print_info "Cible   : $TARGET_URL"
print_info "Threads : $THREADS | Timeout : $TIMEOUT"
print_info "Sortie  : $OUTPUT_FILE"

if [ "$SCAN_TYPE" == "1" ]; then
    # === SCAN RÉPERTOIRES ===
    if command -v gobuster &> /dev/null; then
        # Gobuster Dir : On active -s (codes status) et on désactive la blacklist (-b "")
        gobuster dir -u "$TARGET_URL/" -w "$WORDLIST_PATH" \
            -t "$THREADS" --timeout "$TIMEOUT" \
            -k -s "200,204,301,302,307,401,403" -b "" \
            -o "$OUTPUT_FILE"
    else
        ffuf -u "$TARGET_URL/FUZZ" -w "$WORDLIST_PATH" \
            -t "$THREADS" \
            -mc "200,204,301,302,307,401,403" -fs 0 \
            -o "$OUTPUT_FILE" -of md
    fi
else
    # === SCAN SOUS-DOMAINES ===
    if command -v gobuster &> /dev/null; then
        # Gobuster Vhost : Pas de flags -s ou -b supportés ici
        gobuster vhost -u "$TARGET_URL" -w "$WORDLIST_PATH" \
            -t "$THREADS" --timeout "$TIMEOUT" \
            -k \
            -o "$OUTPUT_FILE" --append-domain
    else
        # Extraction du domaine pour le header Host de ffuf
        DOMAIN=$(echo "$TARGET_URL" | sed -E 's/https?:\/\///' | cut -d/ -f1 | cut -d: -f1)
        ffuf -u "$TARGET_URL" -w "$WORDLIST_PATH" \
            -H "Host: FUZZ.$DOMAIN" \
            -t "$THREADS" \
            -mc all -fs 0 \
            -o "$OUTPUT_FILE" -of md
    fi
fi

echo -e "\n${GREEN}${BOLD}--- SCAN TERMINÉ ---${NC}"
# Affichage du résultat s'il existe
ls -lh "$OUTPUT_FILE" 2>/dev/null
