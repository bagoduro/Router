Mega scan porta 80 em router btforce

MUDAR PARA HTTP

comandos bestas e fora de contexto para eu entender


O arquivo scan.sh você precisa ajustar dentro o caminho da pasta que você colocará os arquivos. O resto é basicamente rodar o scan.sh, definir qual range, porta 80, terminando, exportar os IPs....sair.....e rodar o python3 router.py

====================================================================

source venv/bin/activate

sudo cp /root/5555/iprtsp.txt .
grep 'open tcp 80' iprtsp.txt | awk '{print $4}' > ips37777.txt

grep 'open tcp 80' iprtsp.txt | awk '{print $4}' > ips37777.txt

scp -i "C:\Users\LENOVO\Desktop\Ubuntu\chave-projeto.pem" ubuntu@3.239.90.226:~/Router/validacao_hg8145v5_20260520_1012.csv C:\Users\LENOVO\Desktop\

scp -i "C:\Users\LENOVO\Desktop\Ubuntu\chave-projeto.pem" ubuntu@98.84.13.100:~/Router/validacao_hg8145v5_20260520_1421.csv C:\Users\LENOVO\Desktop\

Reset Assignment

sed -i 's|/root/5555/last_run.conf|./last_run.conf|g' scan.sh
sed -i 's|/root/5555/iprtsp.txt|./iprtsp.txt|g' scan.sh
sed -i 's|/root/5555/ips554.txt|./ips554.txt|g' scan.sh
sed -i 's|/root/5555/ips37777.txt|./ips37777.txt|g' scan.sh

=================ETAPA 1====================================================

cd ~/Router |
python3 -m venv venv |
source venv/bin/activate |
pip install httpx |
python3 router.py |

grep -E 'open tcp (554|8554)' "$output_file" | awk '{print $4}' > ./ips554.txt
grep -E 'open tcp (37776|37777|5555|80)' "$output_file" | awk '{print $4}' > ./ips37777.txt

scp -i "C:\Users\LENOVO\Desktop\Ubuntu\chave-projeto.pem" ubuntu@174.129.151.178:~/Router/validacao_hg8145v5_20260522_2001.csv C:\Users\LENOVO\Desktop\
