# Distance-Online: servidor próprio do Distance para jogar com amigos

Servidor e programa para jogar o multiplayer do *Distance* (Steam) num servidor seu, entrando **direto pelo IP**, em casa ou por VPN (ZeroTier), sem aparecer na lista pública.

> Projeto pessoal, para cópias próprias do jogo. Não inclui nenhum arquivo do jogo.

O programa do servidor é o [Corecii/Distance-Server](https://github.com/Corecii/Distance-Server) **0.4.0**, de janeiro de 2021, sem mudanças no código dele.
Este projeto usa esse servidor com a **versão atual do jogo (7067)** e acrescenta o que faltava:

- **Painel de entrar por IP no jogo.** O Distance ainda tem esse painel, mas escondido. O programa do PC liga o painel e o põe na frente da lista.
- **Instalador para Linux**, que baixa o servidor original, confere o arquivo e liga como serviço.
- **Portas de depuração fechadas.** O pacote original é uma versão de desenvolvimento da Unity e deixava a depuração aberta para toda a rede.

## Situação (01/01/2027)

| Teste | Resultado |
|---|---|
| Entrar pelo painel de IP, na rede de casa | ✅ |
| Corrida até o fim e troca de pista | ✅ (1 jogador) |
| Servidor responde pelo ZeroTier | ✅ |
| Dois ou mais jogadores | falta testar |
| Entrar no jogo pelo ZeroTier | falta testar |

Só funciona no PC. Os zips prontos estão na página de releases: um para **PC** (quem joga) e um para o **servidor** (quem hospeda).

## PC (todos que vão jogar)
1. Feche o Distance.
2. Abra `LIGAR-PAINEL-IP.cmd`. Ele acha o jogo na Steam sozinho.
3. No jogo, vá em **Multiplayer > Online > Browse**. No painel de IP, embaixo à direita, ponha o IP de quem hospeda e a porta `45671`. A senha fica vazia, a não ser que o servidor tenha uma.

O programa muda poucos bytes em dois arquivos (`level2` e `resources.assets`) e antes confere se a versão é a certa; se não for, não altera nada.
Para desfazer, use `VOLTAR-AO-ORIGINAL.cmd`. Se a Steam atualizar ou verificar o jogo, o painel some e é só rodar de novo.

## Servidor (só quem hospeda)
Precisa de Linux x86_64 com `curl` e `unzip`, e de um Windows com o jogo para o primeiro passo.

1. **No Windows**, gere a `Distance.dll` a partir da sua cópia do jogo. Ele só lê o jogo:
   ```powershell
   powershell -ExecutionPolicy Bypass -File GerarDistanceDll.ps1 -Pasta "C:\Program Files (x86)\Steam\steamapps\common\Distance"
   ```
   **Não publique essa DLL:** é código do jogo. Se o jogo atualizar, gere de novo.
2. **No Linux**, copie a pasta `servidor` com a `Distance.dll` e rode:
   ```bash
   bash instalar.sh ./Distance.dll
   ```

Fica em `~/distance-local`, como serviço do usuário `distance`.

| Porta | Para quê |
|---|---|
| UDP 45671 | o jogo |
| TCP 45683 | estado do servidor, só na própria máquina: `curl http://127.0.0.1:45683/summary` |

Nome, número de jogadores e mensagem ficam em `~/distance-local/dados/BasicAutoServer.json`. Para exigir senha, acrescente `"PrivateServerPassword": "sua senha"`.
Depois de mudar: `systemctl --user restart distance`.

**Use em rede de casa ou VPN.** Sem senha, quem alcança a porta consegue entrar.

## Créditos
- Servidor, plugins e conversor: [Corecii](https://github.com/Corecii/Distance-Server), licença MIT. São baixados do projeto original, não estão copiados aqui.
- *Distance* é da Refract. Este projeto não tem ligação com eles.
