ARG DOCKER_IMAGE_BASE=python:3.13.10-slim-trixie \
    VERSION_UV=latest
FROM ghcr.io/astral-sh/uv:${VERSION_UV} AS uv
FROM ${DOCKER_IMAGE_BASE}
ARG VERSION_CHROMEDRIVER
# - Using uv in Docker | uv
#   https://docs.astral.sh/uv/guides/integration/docker/#installing-uv
COPY --from=uv /uv /uvx /bin/
# - Using uv in Docker | uv
#   https://docs.astral.sh/uv/guides/integration/docker/#caching
ENV UV_LINK_MODE=copy
RUN apt-get update && apt-get install -y --no-install-recommends \
    # To download Chromedriver
    wget/stable \
    # To install the Chromedriver
    unzip/stable \
    # To run as the user: selenium when development
    sudo/stable \
    # To have a virtual screen to run selenium as headless
    # - Answer: selenium - What is difference between Xvfb and Chromedriver and when to use them - Stack Overflow
    #   https://stackoverflow.com/a/41460456/12721873
    xvfb/stable \
    # - pythonでseleniumを使ってスクリーンショットを撮ると、日本語が文字化けしてしまう | プログラミング学習サイト【侍テラコヤ】
    #   https://terakoya.sejuku.net/question/detail/33885)
    fonts-ipafont-gothic/stable \
    # For running Semgrep, otherwise following error occurs:
    # Fatal error: exception Failure: ca-certs: no trust anchor file found, looked into
    #   /etc/ssl/certs/ca-certificates.crt,
    #   /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem,
    #   /etc/ssl/ca-bundle.pem.
    ca-certificates/stable \
    # To add apt-key to set up the PPA
    gnupg/stable \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*
# See:
# - Dockerfile with chromedriver
#   https://gist.github.com/varyonic/dea40abcf3dd891d204ef235c6e8dd79
# - Linux Software Repositories – Google
#   https://www.google.com/linuxrepositories/
# Set up the Chrome PPA
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | apt-key add -
RUN echo "deb http://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google.list
# Update the package list and install chrome
RUN apt-get update && apt-get install -y --no-install-recommends \
    google-chrome-stable/stable \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*
# Set up Chromedriver Environment variables
ENV CHROMEDRIVER_DIR=/chromedriver
RUN mkdir "${CHROMEDRIVER_DIR}" \
# - Chrome for Testing availability
#   https://googlechromelabs.github.io/chrome-for-testing/
 && wget -q --continue -P "${CHROMEDRIVER_DIR}" "https://storage.googleapis.com/chrome-for-testing-public/${VERSION_CHROMEDRIVER}/linux64/chromedriver-linux64.zip" \
 && unzip "${CHROMEDRIVER_DIR}/chromedriver*" -d "${CHROMEDRIVER_DIR}"
# Put Chromedriver into the PATH
ENV PATH=$CHROMEDRIVER_DIR:$PATH
WORKDIR /workspace
RUN groupadd -g 1001 selenium \
 && useradd -m -s /bin/bash -u 1001 -g 1001 selenium \
 && install -d -o selenium -g root /workspace/.selenium-cache
# The uv command also errors out when installing semgrep:
# - Getting semgrep-core in pipenv · Issue #2929 · semgrep/semgrep
#   https://github.com/semgrep/semgrep/issues/2929#issuecomment-818994969
ENV SEMGREP_SKIP_BIN=true
# To avoid to use Chrome option: --no-sandbox, which is a security risk
USER selenium
ENTRYPOINT ["uv", "run"]
