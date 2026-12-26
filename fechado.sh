# fecha SAIDA.enc FICHEIROS... | abre FICHEIRO.enc [-C pasta] : AES-256 com a chave da variavel CHAVE, que nunca e escrita no registo
set -eo pipefail
[ -n "$CHAVE" ] || { echo "falta a chave"; exit 1; }; export CHAVE
fecha() { local o=$1; shift; tar cz "$@" | openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -salt -pass env:CHAVE -out "$o"; }
abre() { local i=$1; shift; openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -pass env:CHAVE -in "$i" | tar xz "$@"; }
# com VERSAO, o motor ja veio do repositorio privado para motor/; sem ela, abre-se o que esta encriptado
abre_tudo() { [ -n "$VERSAO" ] && { ln -sfn motor/historias historias_ ; rm -rf historias; mv historias_ historias; return; }; abre base.enc; abre motor.enc; abre "historias/$N.enc"; }
# o que os programas escrevem fica fechado; se falharem, o registo sai em registo.enc
calado() { "$@" >> registo.txt 2>&1 || { local r=$?; fecha registo.enc registo.txt; echo "falhou (detalhes em registo.enc)"; exit $r; }; }
ffmpeg_novo() { curl -sL --retry 4 https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz | tar xJ; export PATH="$PWD/$(ls -d ffmpeg-master-*)/bin:$PATH"; }
