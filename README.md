# plt2inkscape

English documentation. For Portuguese, see [README-BR.md](README-BR.md).

Input extension for [Inkscape](https://inkscape.org/) that lets you open and view **HP-GL/PLT** (`.plt`) and **HP-GL** (`.hpgl`) files.

Conversion is handled by [plotconvert](https://github.com/rhafaelcm/plotconvert), which turns the file into SVG before Inkscape loads it.

## Requirements

- Inkscape 1.1 or newer (Python 3)
- `curl` and `rsync` (for the install script)

## Install and update

```bash
./install.sh
```

Or:

```bash
./install-and-update.sh
```

The script automatically detects whether Inkscape is installed via Flatpak or natively, syncs the extension files, and manages the `plotconvert` binary:

- **First install:** downloads the latest converter release.
- **Already installed:** compares the local version with the latest GitHub release and downloads only when a newer version is available.
- **Always:** updates the extension files (`.inx`, `.py`, etc.).

To pin a specific version:

```bash
PLOTCONVERT_VERSION=v0.5.0 ./install.sh
```

Restart Inkscape after installation or update.

## Manual installation

1. Copy this folder into the Inkscape extensions directory:

   - **Flatpak:** `~/.var/app/org.inkscape.Inkscape/config/inkscape/extensions/plt2inkscape/`
   - **Native:** `~/.config/inkscape/extensions/plt2inkscape/`

2. Create the `bin/` folder inside the extension and download the binary:

   ```bash
   mkdir -p bin
   curl -fsSL -o bin/plotconvert-linux-x86_64 \
     https://github.com/rhafaelcm/plotconvert/releases/latest/download/plotconvert-linux-x86_64
   chmod +x bin/plotconvert-linux-x86_64
   ```

   On Windows, use `plotconvert-windows-x86_64.exe` from the same URL (`.../releases/latest/download/plotconvert-windows-x86_64.exe`).

3. Restart Inkscape.

## Usage

1. Open Inkscape.
2. Go to **File -> Open** (or **File -> Import**).
3. Select the **HP-GL/PLT (*.plt)** or **HP-GL (*.hpgl)** filter.
4. Choose the file and click **Open**.

The drawing is converted to SVG and shown in the document. Plotter pens appear as layers `PEN_001`, `PEN_002`, and so on.

## Troubleshooting

### `.hpgl` files do not open

Inkscape already includes a native `.hpgl` input extension that may take precedence when opening via double-click or the command line. In that case, use **File -> Open**, explicitly select the **HP-GL (*.hpgl)** filter from this extension, and choose the file.

### Other errors

If the extension does not appear or conversion fails, check the error log:

- **Flatpak:** `~/.var/app/org.inkscape.Inkscape/config/inkscape/extension-errors.log`
- **Native:** `~/.config/inkscape/extension-errors.log`

Also confirm that the binary exists and is executable:

```bash
ls -l ~/.var/app/org.inkscape.Inkscape/config/inkscape/extensions/plt2inkscape/bin/
```

## Structure

```
plt2inkscape/
├── plt2inkscape_plt.inx   # registers *.plt
├── plt2inkscape_hpgl.inx  # registers *.hpgl
├── plt_input.py           # entry point for .plt
├── hpgl_input.py          # entry point for .hpgl
├── plt2inkscape.py        # conversion logic
├── bin/                   # plotconvert binary (downloaded on install)
├── install.sh             # install and update
├── install-and-update.sh  # shortcut to install.sh
├── README.md              # English documentation
└── README-BR.md           # Portuguese documentation
```

## License

MIT — see [LICENSE](LICENSE).

The [plotconvert](https://github.com/rhafaelcm/plotconvert) converter is also distributed under the MIT license.
