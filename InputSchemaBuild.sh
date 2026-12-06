#!/usr/bin/env bash
# encoding: utf-8
set -e

# 小鸢吴语输入法（hamster-iris）内置方案构建脚本（基于 imfuxiao/Hamster 上游脚本修改）：
# 1. 从 librime 依赖包提取 OpenCC 简繁转换词典（Apache-2.0）
# 2. 拉取基础共享配置 rime-base-shared-support（MIT）
# 3. 加入小鸢吴语两方案（wugniu_suwu / wugniu_lumozy，含全量搜狗词表、
#    luna_pinyin / stroke 反查依赖、essay 八股文语料与吴语 opencc/lua 数据）
# 4. 打包生成 Resources/SharedSupport/SharedSupport.zip（首次运行解压进 Rime 共享目录）
#
# 与上游的差异：本仓库只内置吴语两方案，不再下载第三方预置方案包 wanxiang-mini.zip。

if [[ -z "${CI_PRIMARY_REPOSITORY_PATH}" ]]; then
  CI_PRIMARY_REPOSITORY_PATH="$PWD"
fi

# 下文 .deps 等相对路径都以仓库根目录为基准。
cd "${CI_PRIMARY_REPOSITORY_PATH}"

# 下载 librime 依赖包（仅用于提取 share/opencc 词典）
rime_version=1.18.0
rime_deps_archive="rime-deps-${rime_version}-macOS-universal.tar.bz2"
rime_deps_download_url="https://github.com/rime/librime/releases/download/${rime_version}/${rime_deps_archive}"

rm -rf .deps && mkdir -p .deps && (
  cd .deps
  curl -fL --retry 3 -o "${rime_deps_archive}" "${rime_deps_download_url}"
  tar --bzip2 -xf "${rime_deps_archive}"
)

OUTPUT="${CI_PRIMARY_REPOSITORY_PATH}/.tmp"
DST_PATH="${OUTPUT}/SharedSupport"
rm -rf .plum "${OUTPUT}"
mkdir -p "${DST_PATH}/opencc"
cp -r .deps/share/opencc "${DST_PATH}"

# 拉取基础共享配置（default.yaml / key_bindings.yaml / punctuation.yaml / symbols.yaml）
shared_support_cache_dir=".deps/rime-base-shared-support"
git clone --depth 1 https://github.com/imfuxiao/rime-base-shared-support.git "${shared_support_cache_dir}"
cp "${shared_support_cache_dir}"/*.yaml "${DST_PATH}/"

# 小鸢吴语两方案与全部词库（含 default.custom.yaml：schema_list 只含两吴语方案）
cp -R "${CI_PRIMARY_REPOSITORY_PATH}/InputSchemas/iris-wugniu/." "${DST_PATH}/"

# 生成 SharedSupport.zip
mkdir -p "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport"
(
  cp "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/hamster.yaml" "${DST_PATH}"
  cd "${DST_PATH}/"
  zip -r SharedSupport.zip ./*
) && cp "${DST_PATH}/SharedSupport.zip" "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/"

echo "Input schema build completed."
ls -la "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/"
