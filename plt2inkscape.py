"""Inkscape input extension for HP-GL/PLT files via plotconvert."""

import os
import subprocess
import sys

import inkex


class Plt2InkscapeBase(inkex.CallExtension):
    """Convert PLT/HP-GL to SVG using the bundled plotconvert binary."""

    output_ext = "svg"

    def plotconvert_executable(self):
        base_dir = os.path.dirname(os.path.realpath(__file__))
        if sys.platform == "win32":
            name = "plotconvert-windows-x86_64.exe"
        else:
            name = "plotconvert-linux-x86_64"
        return os.path.join(base_dir, "bin", name)

    def call(self, input_file, output_file):
        executable = self.plotconvert_executable()

        if not os.path.isfile(executable):
            inkex.errormsg(
                f"plotconvert not found at:\n{executable}\n\n"
                "Run install.sh to download the binary."
            )
            sys.exit(1)

        if not os.access(executable, os.X_OK) and sys.platform != "win32":
            inkex.errormsg(
                f"plotconvert is not executable:\n{executable}\n\n"
                "Run: chmod +x bin/plotconvert-linux-x86_64"
            )
            sys.exit(1)

        result = subprocess.run(
            [executable, "--to", "svg", "-o", output_file, input_file],
            capture_output=True,
            text=True,
            check=False,
        )
        if result.returncode != 0:
            details = result.stderr.strip() or result.stdout.strip() or "unknown error"
            inkex.errormsg(f"Failed to convert {input_file}:\n{details}")
            sys.exit(1)


class PltInput(Plt2InkscapeBase):
    input_ext = "plt"


class HpglInput(Plt2InkscapeBase):
    input_ext = "hpgl"
