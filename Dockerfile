# J2-résumé: render a CV kept in a JSON or YAML file into a PDF
#
#   docker run --rm -v "$PWD:/cv" ghcr.io/avivace/j2-resume cv.yaml [timeline|single|plain]
#
# writes resume.pdf next to cv.yaml
FROM debian:trixie-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      python3 python3-jinja2 python3-yaml \
      texlive-xetex texlive-latex-recommended texlive-latex-extra texlive-pictures \
      texlive-fonts-recommended cm-super-minimal fonts-roboto-unhinted \
      curl ca-certificates unzip \
 # Roboto Mono: only this file of the large texlive-fonts-extra, from CTAN's roboto package
 && curl -fsSL -o /tmp/roboto.zip https://mirrors.ctan.org/fonts/roboto.zip \
 && mkdir -p /usr/local/share/texmf/fonts/opentype/google/roboto \
 && unzip -j /tmp/roboto.zip roboto/opentype/RobotoMono-Regular.otf \
      -d /usr/local/share/texmf/fonts/opentype/google/roboto \
 && mktexlsr \
 && rm /tmp/roboto.zip \
 && apt-get purge -y curl unzip && apt-get autoremove -y \
 && rm -rf /var/lib/apt/lists/*

COPY j2tex.py res.cls template-timeline.tex template-redinter.tex template-nonfancy.tex /opt/j2-resume/
COPY docker/entrypoint.sh /usr/local/bin/j2-resume

WORKDIR /cv
ENTRYPOINT ["j2-resume"]
