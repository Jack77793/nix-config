{ stdenvNoCC, fetchzip }:

let
  version = "3.5.1";
in
stdenvNoCC.mkDerivation {
  pname = "eisvogel-template";
  inherit version;

  src = fetchzip {
    url = "https://github.com/Wandmalfarbe/pandoc-latex-template/releases/download/v${version}/Eisvogel-${version}.tar.gz";
    stripRoot = true;
    hash = "sha256-s3jTvLlBuHnU2PJdU9xmW7BGfDd8LSB+nHEzg1R/yw8=";
  };

  installPhase = ''
    mkdir -p $out/share/
    cp Eisvogel-${version}/eisvogel.latex $out/share/
    cp Eisvogel-${version}/eisvogel.beamer $out/share/
  '';
}
