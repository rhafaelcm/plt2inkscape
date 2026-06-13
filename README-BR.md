# plt2inkscape

Documentação em português. Para inglês, veja [README.md](README.md).

Extensão de entrada para o [Inkscape](https://inkscape.org/) que permite abrir e visualizar arquivos **HP-GL/PLT** (`.plt`) e **HP-GL** (`.hpgl`).

A conversão é feita pelo [plotconvert](https://github.com/rhafaelcm/plotconvert), que transforma o arquivo em SVG antes de carregá-lo no Inkscape.

## Pré-requisitos

- Inkscape 1.1 ou superior (Python 3)
- `curl` e `rsync` (para o script de instalação)

## Instalação e atualização

```bash
./install.sh
```

Ou:

```bash
./install-and-update.sh
```

O script detecta automaticamente se o Inkscape está instalado via Flatpak ou de forma nativa, sincroniza os arquivos da extensão e gerencia o binário `plotconvert`:

- **Primeira instalação:** baixa a última release do conversor.
- **Já instalado:** compara a versão local com a última release no GitHub e só baixa se houver versão mais nova.
- **Sempre:** atualiza os arquivos da extensão (`.inx`, `.py`, etc.).

Para forçar uma versão específica:

```bash
PLOTCONVERT_VERSION=v0.5.0 ./install.sh
```

Reinicie o Inkscape após a instalação ou atualização.

## Instalação manual

1. Copie esta pasta para o diretório de extensões do Inkscape:

   - **Flatpak:** `~/.var/app/org.inkscape.Inkscape/config/inkscape/extensions/plt2inkscape/`
   - **Nativo:** `~/.config/inkscape/extensions/plt2inkscape/`

2. Crie a pasta `bin/` dentro da extensão e baixe o binário:

   ```bash
   mkdir -p bin
   curl -fsSL -o bin/plotconvert-linux-x86_64 \
     https://github.com/rhafaelcm/plotconvert/releases/latest/download/plotconvert-linux-x86_64
   chmod +x bin/plotconvert-linux-x86_64
   ```

   No Windows, use `plotconvert-windows-x86_64.exe` da mesma URL (`.../releases/latest/download/plotconvert-windows-x86_64.exe`).

3. Reinicie o Inkscape.

## Uso

1. Abra o Inkscape.
2. Vá em **Arquivo → Abrir** (ou **Arquivo → Importar**).
3. Selecione o filtro **HP-GL/PLT (*.plt)** ou **HP-GL (*.hpgl)**.
4. Escolha o arquivo e clique em **Abrir**.

O desenho será convertido para SVG e exibido no documento. Canetas do plotter aparecem como camadas `PEN_001`, `PEN_002`, etc.

## Solução de problemas

### Arquivos `.hpgl` não abrem

O Inkscape já inclui uma extensão nativa para `.hpgl` que pode ter precedência ao abrir pelo duplo-clique ou pela linha de comando. Nesse caso, use **Arquivo → Abrir**, selecione explicitamente o filtro **HP-GL (*.hpgl)** desta extensão e escolha o arquivo.

### Outros erros

Se a extensão não aparecer ou falhar na conversão, verifique o log de erros:

- **Flatpak:** `~/.var/app/org.inkscape.Inkscape/config/inkscape/extension-errors.log`
- **Nativo:** `~/.config/inkscape/extension-errors.log`

Confirme também que o binário existe e é executável:

```bash
ls -l ~/.var/app/org.inkscape.Inkscape/config/inkscape/extensions/plt2inkscape/bin/
```

## Estrutura

```
plt2inkscape/
├── plt2inkscape_plt.inx   # registra *.plt
├── plt2inkscape_hpgl.inx  # registra *.hpgl
├── plt_input.py           # entrada para .plt
├── hpgl_input.py          # entrada para .hpgl
├── plt2inkscape.py        # lógica de conversão
├── bin/                   # binário plotconvert (baixado na instalação)
├── install.sh             # instalação e atualização
├── install-and-update.sh  # atalho para install.sh
├── README.md              # documentação em inglês
└── README-BR.md           # documentação em português
```

## Licença

MIT — veja [LICENSE](LICENSE).

O conversor [plotconvert](https://github.com/rhafaelcm/plotconvert) também é distribuído sob licença MIT.
