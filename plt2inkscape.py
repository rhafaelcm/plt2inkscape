"""Inkscape input/output extension for HP-GL/PLT files via plotconvert."""

import os
import subprocess
import sys

import inkex

DIALECT_HPGL2 = "hpgl2"
DIALECT_HPGL = "hpgl"
DEFAULT_DIALECT = DIALECT_HPGL2


def plotconvert_executable():
    base_dir = os.path.dirname(os.path.realpath(__file__))
    if sys.platform == "win32":
        name = "plotconvert-windows-x86_64.exe"
    else:
        name = "plotconvert-linux-x86_64"
    return os.path.join(base_dir, "bin", name)


def ensure_plotconvert_executable(executable):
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


def run_plotconvert(executable, args):
    result = subprocess.run(
        [executable, *args],
        capture_output=True,
        text=True,
        check=False,
    )
    if result.returncode != 0:
        details = result.stderr.strip() or result.stdout.strip() or "unknown error"
        inkex.errormsg(f"plotconvert failed:\n{details}")
        sys.exit(1)


def add_dialect_argument(pars):
    pars.add_argument(
        "--dialect",
        default=DEFAULT_DIALECT,
        choices=[DIALECT_HPGL2, DIALECT_HPGL],
        help="HP-GL dialect",
    )


def plotconvert_import_args(dialect):
    args = ["--to", "svg"]
    if dialect == DIALECT_HPGL:
        args.extend(["--plt-dialect", DIALECT_HPGL])
    return args


def plotconvert_export_args(dialect):
    if dialect == DIALECT_HPGL:
        return ["--to", DIALECT_HPGL]
    return ["--to", DIALECT_HPGL2]


class Plt2InkscapeInputBase(inkex.CallExtension):
    """Convert PLT/HP-GL to SVG using the bundled plotconvert binary."""

    output_ext = "svg"

    def add_arguments(self, pars):
        add_dialect_argument(pars)

    def call(self, input_file, output_file):
        executable = plotconvert_executable()
        ensure_plotconvert_executable(executable)
        dialect = getattr(self.options, "dialect", DEFAULT_DIALECT)
        run_plotconvert(
            executable,
            [
                *plotconvert_import_args(dialect),
                "-o",
                output_file,
                input_file,
            ],
        )


def prepare_document_for_export(document):
    """Remove Inkscape metadata that prevents plotconvert from reading geometry."""
    svg_ns = inkex.NSS["svg"]

    for defs in document.findall(f".//{{{svg_ns}}}defs"):
        if len(defs) == 0 and defs.getparent() is not None:
            defs.getparent().remove(defs)

    for node in document.xpath(
        "//sodipodi:namedview | //inkscape:metadata",
        namespaces=inkex.NSS,
    ):
        if node.getparent() is not None:
            node.getparent().remove(node)


class Plt2InkscapeOutputBase(inkex.OutputExtension):
    """Convert the Inkscape document to PLT/HP-GL using plotconvert."""

    file_ext = "plt"

    def add_arguments(self, pars):
        add_dialect_argument(pars)

    def save(self, stream):
        executable = plotconvert_executable()
        ensure_plotconvert_executable(executable)

        svg_path = os.path.join(self.tempdir, "input.svg")
        output_path = os.path.join(self.tempdir, f"output.{self.file_ext}")
        dialect = getattr(self.options, "dialect", DEFAULT_DIALECT)

        prepare_document_for_export(self.document)

        with open(svg_path, "wb") as svg_file:
            self.document.write(svg_file)

        run_plotconvert(
            executable,
            [
                *plotconvert_export_args(dialect),
                "-o",
                output_path,
                svg_path,
            ],
        )

        with open(output_path, "rb") as output_file:
            stream.write(output_file.read())


class PltInput(Plt2InkscapeInputBase):
    input_ext = "plt"


class HpglInput(Plt2InkscapeInputBase):
    input_ext = "hpgl"


class PltOutput(Plt2InkscapeOutputBase):
    file_ext = "plt"


class HpglOutput(Plt2InkscapeOutputBase):
    file_ext = "hpgl"
