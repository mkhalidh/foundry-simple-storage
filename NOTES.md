# Foundry + Sepolia — Meri Practice Notes

Simple cheat-sheet: Foundry project ko seedha **Ethereum Sepolia testnet** pe
compile, test, deploy aur interact karne ke liye. (Anvil / Ganache / localhost
istemaal NAHI karte.)

---

## Zaroori terms (yaad rakho)

| Term | Matlab |
|------|--------|
| **Account (address + private key)** | Asli wallet — ETH isi mein hota hai. Blockchain pe rehta hai. |
| **MetaMask** | App jo account ko dekhne/use karne deti hai (browser). |
| **Foundry** | Command-line tool (VS Code terminal) — MetaMask ka alternative. |
| **RPC URL** | Network ka darwaza (Alchemy). Foundry isi se Sepolia se baat karta hai. |
| **Wallet address** | Account ka public pata (share karna safe). |
| **Private key** | Account ka secret (KABHI share mat karo). |
| **Gas** | Transaction ki fee (sirf likhne/deploy pe lagti hai). |
| **Sepolia Chain ID** | `11155111` |

---

## Git Bash + .env variables (zaroori basics)

### Terminal Git Bash honi chahiye
`source` aur `$SEPOLIA_RPC_URL` syntax **sirf Git Bash** mein chalta hai —
PowerShell ya CMD mein NAHI. VS Code terminal dropdown se **Git Bash** choose karo
(terminal pe `bash` likha hona chahiye).

### Har naye terminal mein SABSE PEHLE
```bash
source .env
```
> `.env` ki values (RPC + key) terminal mein load karta hai.
> Naya terminal = dobara `source .env` chalao. (Ye `git fetch` se alag hai —
> `git` ka isse koi taalluq nahi.)

### Variable DEKHNA hai? -> `echo` lagao
```bash
echo "$SEPOLIA_RPC_URL"
```
Ye tumhara RPC URL print karega. Agar khaali aaya -> `source .env` nahi chala,
ya tum PowerShell mein ho.

### Variable akela mat likho (ye command NAHI hai)
Sirf `$SEPOLIA_RPC_URL` likhne se shell usay command samajh ke chalane ki koshish
karta hai aur fail hota hai (`command not found`). Variable hamesha ya to `echo`
ke saath dekho, ya kisi command ke **andar** istemaal karo:
```bash
cast chain-id --rpc-url "$SEPOLIA_RPC_URL"
```

### Quick confirm (ye 2 line chala ke check karo)
```bash
source .env
echo "$SEPOLIA_RPC_URL"
```
URL print ho gaya = sab theek.

---

## Commands — step by step

### 1. Connection check
```bash
cast chain-id --rpc-url "$SEPOLIA_RPC_URL"
```
Expected: `11155111`

### 2. Compile
```bash
forge build
```
Expected: `Compiler run successful!`

### 3. Tests chalao (LOCAL — Sepolia pe nahi jaata)
```bash
forge test -vvv
```
Expected: `5 passed`

### 4. Account + balance dekho
```bash
cast wallet address --private-key "$PRIVATE_KEY"
cast balance $(cast wallet address --private-key "$PRIVATE_KEY") --rpc-url "$SEPOLIA_RPC_URL" --ether
```

### 5. Deploy ka DRY-RUN (kuch bhejta nahi, safe)
```bash
forge script script/DeploySimpleStorage.s.sol:DeploySimpleStorage \
  --rpc-url "$SEPOLIA_RPC_URL" -vvvv
```
Expected: `SIMULATION COMPLETE`

### 6. ASLI deploy (nayi transaction, thoda gas lagega)
```bash
forge script script/DeploySimpleStorage.s.sol:DeploySimpleStorage \
  --rpc-url "$SEPOLIA_RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --broadcast -vvvv
```
Expected: `ONCHAIN EXECUTION COMPLETE & SUCCESSFUL` + naya contract address.
(Har deploy naya address banata hai.)

> NOTE: neeche jo address `0xd264127183a556e7383d5566839ea32a1b1c2b45` hai, wo
> MERA pehla deployed contract hai. Ye commands SEEDHA copy-paste chalengi.
> Agar tum NAYA contract deploy karo (Step 6), to us naye address se replace karna.

### 7. Contract se PARHO (free, koi transaction nahi)
```bash
cast call 0xd264127183a556e7383d5566839ea32a1b1c2b45 "retrieve()(uint256)" --rpc-url "$SEPOLIA_RPC_URL"
```

### 8. Contract mein LIKHO (nayi transaction, gas lagega) — EK hi line
```bash
cast send 0xd264127183a556e7383d5566839ea32a1b1c2b45 "store(uint256)" 77 --rpc-url "$SEPOLIA_RPC_URL" --private-key "$PRIVATE_KEY"
```
Phir Step 7 dobara chalao -> ab `77` aayega.

### 9. Etherscan pe dekho
```
https://sepolia.etherscan.io/address/0xd264127183a556e7383d5566839ea32a1b1c2b45
```

---

## 4 layers ka farq (asli seekh)

| Command | Blockchain pe gaya? | Transaction bani? | Gas laga? |
|---|:---:|:---:|:---:|
| `forge test` | Nahi (local) | Nahi | Nahi |
| `cast call` (parhna) | Haan (sirf read) | Nahi | Nahi (free) |
| `cast send` (likhna) | Haan (write) | Haan | Haan |
| `forge script --broadcast` (deploy) | Haan | Haan | Haan |

Rule: **badalna/likhna/deploy = transaction + gas. Sirf parhna = free.**

---

## Jo galtiyan har beginner karta hai

1. **Naya terminal** -> `source .env` bhoolna (phir `$SEPOLIA_RPC_URL` khaali).
2. **Private key `0x` se shuru honi chahiye** `.env` mein. MetaMask `0x` ke
   baghair export karti hai — khud laga lo. (`cast` chalti hai bina 0x,
   lekin `forge script` ka `vm.envUint` fail ho jaata hai.)

## Security

- `.env` git-ignored hai — KABHI commit ya share mat karo.
- Private key sirf ek **dedicated, disposable test account** ka plain-text mein
  rakho. Asli funds wale wallet ki key kabhi plain-text mein mat daalo.
- Zyada mehfooz tareeqa: Foundry **encrypted keystore** (`cast wallet import`).

---

## Pehli baar jo deploy hua (reference)

- Contract: `0xd264127183a556e7383d5566839ea32a1b1c2b45`
- Deploy tx: `0x555b6b5bf984881a788ed67247182503dc4ae0822d19ee09ed251e9d5641f9ca`
- `store(42)` tx: `0x518cb386bf450c75570973e1cc832de9e1d7df3a4a918bf9e81e5ebe83aac335`
- Network: Sepolia (chain id 11155111)
