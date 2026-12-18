#!/usr/bin/env bash

set -o xtrace -o nounset -o pipefail -o errexit

export CARGO_PROFILE_RELEASE_STRIP=symbols
export CARGO_PROFILE_RELEASE_LTO=fat
export OPENSSL_DIR=${PREFIX}
export OPENSSL_NO_VENDOR=1

cargo-bundle-licenses \
    --format yaml \
    --output THIRDPARTY.yml

# build statically linked binary with Rust
# Default features minus `vendored_curl`: link conda-forge's libcurl instead of
# building curl-sys' bundled curl 8.4.0, which does not compile against OpenSSL 4.
cargo install --bins --no-track --locked --root ${PREFIX} --path . \
    --no-default-features \
    --features plugins_from_target,web_server_capability,terminal

if [[ ${build_platform} == ${target_platform} ]]; then
    mkdir -p ${PREFIX}/etc/bash_completion.d
    mkdir -p ${PREFIX}/share/fish/vendor_completions.d
    mkdir -p ${PREFIX}/share/zsh/site-functions
    zellij setup --generate-completion bash > ${PREFIX}/etc/bash_completion.d/zellij
    zellij setup --generate-completion fish > ${PREFIX}/share/fish/vendor_completions.d/zellij.fish
    zellij setup --generate-completion zsh > ${PREFIX}/share/zsh/site-functions/_zellij
fi

# Tell `pixi global` to not set CONDA_PREFIX during activation
# https://pixi.sh/dev/global_tools/introduction/#opt-out-of-conda_prefix
mkdir -p "${PREFIX}/etc/pixi/zellij"
touch "${PREFIX}/etc/pixi/zellij/global-ignore-conda-prefix"
