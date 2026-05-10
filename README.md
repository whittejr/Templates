<div align="center">
  <h1>🧠 Ambiente de Desenvolvimento Multi-MCU</h1>
  <p>Um workspace isolado e escalável para firmware em STM32, CH32 (RISC-V), nRF e outros.</p>
</div>

---

## 📖 Introdução

Este repositório evoluiu de um template focado apenas em STM32 para uma infraestrutura robusta e modular compatível com múltiplos fabricantes e arquiteturas (ARM Cortex-M e RISC-V). Utilizando **Docker**, **CMake** e uma estrutura de toolchains isolados, ele garante um ambiente de desenvolvimento profissional, reprodutível e livre de conflitos na sua máquina host.

### Diferenciais desta Versão:

* 🌍 **Multi-Vendor:** Suporte estruturado para STMicroelectronics, WCH (CH32), Nordic Semiconductor e fácil de estender para outros.
* 🏗️ **Arquiteturas Múltiplas:** Configurações prontas para ARM (gcc-arm-none-eabi) e RISC-V (riscv-none-elf).
* 📦 **SDK Manager:** Script inteligente para baixar e gerenciar apenas as partes necessárias das SDKs oficiais via sparse-checkout.
* 🛠️ **Presets Unificados:** Alternância simples entre chips e arquiteturas via CMake Presets no VSCode.

---

## 📑 Índice

1. [Pré-requisitos](#-pré-requisitos)
2. [Inicialização do Projeto](#-inicialização-do-projeto)
3. [Setup do SDK (Dependências)](#-setup-do-sdk)
4. [Estrutura do Projeto](#-estrutura-do-projeto)
5. [Configuração do Target](#-configuração-do-target)
6. [Debug e Gravação](#-debug-e-gravação)

---

## 🛠️ Pré-requisitos

Para utilizar este ambiente, você precisará de:

* **Docker Desktop** (com integração WSL2)
* **VSCode** com a Extensão **Dev Containers**
* **USBIPD-WIN** (para repassar dispositivos USB ao container no Windows)

---

## 🚀 Inicialização do Projeto

1. Clone o repositório:
   ```bash
   git clone https://github.com/whittejr/Templates.git
   ```
2. Abra no VSCode e selecione **"Reopen in Container"** na paleta de comandos (`F1`).
3. O container já vem pré-configurado com os toolchains necessários.

---

## ⚙️ Setup do SDK

O novo script `get_sdk.sh` gerencia as bibliotecas de baixo nível de cada fabricante.

1. No terminal do container, execute informando o **fabricante** e a **família**:
   ```bash
   # Para STM32F1
   ./tools/get_sdk.sh stm32 f1

   # Para CH32V (RISC-V)
   ./tools/get_sdk.sh wch 307
   ```
2. Uma interface interativa permitirá selecionar quais pastas da SDK você deseja baixar (ex: Drivers, CMSIS, HAL).
3. O script configurará os submódulos e o sparse-checkout automaticamente em `lib/third_party/`.

---

## 📂 Estrutura do Projeto

A organização foi pensada para isolar o que é genérico do que é específico:

```text
├── cmake/
│   ├── toolchains/     # Arquivos de toolchain (ARM, RISC-V)
│   └── mcu/            # Configurações por fabricante
│       ├── stm32/      # STM32F1, WB, etc.
│       ├── wch/        # CH32V, etc.
│       └── nordic/     # nRF52, etc.
├── core/               # Código da aplicação (Main, Interrupts)
├── lib/
│   ├── BSP/            # Camada de Abstração de Hardware (Interface)
│   └── third_party/    # SDKs dos fabricantes (instaladas via script)
└── tools/              # Scripts de suporte
```

---

## 📦 Configuração do Target

Para trocar o chip de destino:

1. Selecione o **CMake Preset** desejado no VSCode (Barra de status inferior ou `F1: CMake: Select Configure Preset`).
2. Os presets estão definidos em `CMakePresets.json` e configuram automaticamente:
   * `MCU_VENDOR`: Fabricante (ex: `stm32`, `wch`).
   * `MCU_FAMILY`: Família do chip (ex: `stm32wb`, `ch32v30x`).
   * `toolchainFile`: O compilador correto (ARM ou RISC-V).
3. Se o chip for novo, adicione o arquivo `.cmake` correspondente em `cmake/mcu/<vendor>/`.

---

## 🪟 Debug e Gravação

Utilize o **USBIPD** no Windows para conectar seu gravador (ST-Link, WCH-Link, J-Link) ao container:

1. **PowerShell (Host):**
   ```powershell
   usbipd list
   usbipd attach --wsl --busid <BUS-ID>
   ```
2. **VSCode (Container):**
   * Use as tarefas de Build (`Ctrl+Shift+B`) e os perfis de Launch (`F5`) pré-configurados.
   * Certifique-se de ajustar o arquivo SVD em `.vscode/launch.json` para visualizar os registradores corretamente.

---

<div align="center">
  <sub>Feito com ❤️ para a comunidade de sistemas embarcados.</sub>
</div>
