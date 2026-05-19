#!/bin/bash

config_file="/root/5555/last_run.conf"
output_file="/root/5555/iprtsp.txt"

YELLOW='\033[1;33m'
BLUE='\033[1;34m'
NC='\033[0m'

read_config() {
    if [ -f "$config_file" ]; then
        source "$config_file"
    fi
}

save_config() {
    echo "ips=\"$ips\"" > "$config_file"
    echo "portas=\"$portas\"" >> "$config_file"
}

read_config

echo -e "Digite os intervalos de IPs (cole vários CIDRs, um por linha)"
echo -e "Exemplos aceitos:"
echo -e "  ${BLUE}192.168.1.1-192.168.1.255${NC}"
echo -e "  ${BLUE}192.50.0.0/12${NC}"
echo -e "Ou cole assim (um por linha):${NC}"
echo -e "  ${BLUE}185.193.8.0/22"
echo -e "  185.210.244.0/22"
echo -e "  185.247.164.0/22${NC}"
echo -e "Finalize com Enter duas vezes (linha em branco) ou Ctrl+D"
echo -e "IPs anteriores: [${YELLOW}${ips}${NC}]"

unset input_ips
input_ips=()

while IFS= read -r line; do
    line="${line#"${line%%[![:space:]]*}"}"   # trim left
    line="${line%"${line##*[![:space:]]}"}"   # trim right
    
    [[ -z "$line" ]] && break
    
    [[ "$line" =~ ^# ]] && continue
    
    input_ips+=("$line")
done

if [ ${#input_ips[@]} -gt 0 ]; then
    ips=$(IFS=' '; echo "${input_ips[*]}")
fi

echo -e "Digite as portas (${BLUE}554 ou 37777 ou 554,37777${NC}): [${YELLOW}${portas}${NC}]: \c"
read input_portas

portas="${input_portas:-$portas}"

if [ -z "$ips" ] || [ -z "$portas" ]; then
    echo "IPs ou portas vazios."
    exit 1
fi

save_config

interface=$(ip route get 8.8.8.8 | awk '{print $5; exit}')
if [ -z "$interface" ]; then
    echo "Erro ao detectar interface."
    exit 1
fi

echo "Interface detectada: $interface"

# limpa resultado anterior
> "$output_file"

# Normaliza separadores (já está quase limpo, mas mantemos segurança)
ips=$(echo "$ips" | tr ',' ' ' | tr -s '[:space:]' ' ')

for range in $ips; do
    range=$(echo "$range" | tr -d '[:space:]')  # remove qualquer espaço residual

    if [[ -z "$range" ]]; then
        continue
    fi

    if [[ $range =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}/[0-9]{1,2}$ ]] ||
       [[ $range =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}-([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        echo
        echo "▶ Scaneando range: $range"
        sudo masscan -p "$portas" "$range" --rate 30000 -e "$interface" --wait 5 -oL - >> "$output_file"
        if [ $? -ne 0 ]; then
            echo "Erro no masscan para $range"
        fi
    else
        echo "Formato de IP/range inválido ignorado: $range"
    fi
done

echo
echo "Scan concluído. Resultado salvo em $output_file"

mkdir -p /home/scan/

read -p "Deseja extrair IPs das portas? (s/n): " resposta
if [[ "$resposta" =~ ^[sS]$ ]]; then
    grep -E 'open tcp (554|8554)' "$output_file" | awk '{print $4}' > /root/5555/ips554.txt
    grep -E 'open tcp (37776|37777|5555|80)' "$output_file" | awk '{print $4}' > /root/5555/ips37777.txt
    echo "IPs RTSP: /root/5555/ips554.txt"
    echo "IPs DVR: /root/5555/ips37777.txt"
fi

while true; do
    echo
    echo "Escolha o programa:"
    echo "1. SERIAL (DVR)"
    echo "3. Sair"
    read -p "> " opcao
    case $opcao in
        1)
            cd /root/5555/ || { echo "Diretório não encontrado"; continue; }
            if [ -f "ips37777.txt" ]; then
                echo "Executando SERIAL.py..."
                python3 SERIAL.py --file ips37777.txt --threads 170
            else
                echo "Arquivo ips37777.txt não encontrado."
            fi
            ;;
        3)
            echo "Saindo."
            exit 0
            ;;
        *)
            echo "Opção inválida."
            ;;
    esac
    read -p "Executar novamente? (s/n): " repetir
    [[ ! "$repetir" =~ ^[sS]$ ]] && exit 0
done
