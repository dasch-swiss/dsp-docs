#!/bin/bash

set -e

home=$(pwd)
sep='---------------------------------'

stop() {
	echo >&2 "$@"
	exit 0
}

usage() {
	echo "usage: <command> dsp=[main version] api=[api version] app=[app version] tools=[tools version] meta=[meta version] deploy=[false]"
	echo ${sep}
}

v=""
api=""
app=""
tools=""
meta=""

deploy=false

for ARGUMENT in "$@"; do
	KEY=$(echo $ARGUMENT | cut -f1 -d=)

	KEY_LENGTH=${#KEY}
	VALUE="${ARGUMENT:$KEY_LENGTH+1}"
	if [[ $KEY == "dsp" ]]; then
		echo "Prepare new release ${VALUE}"
		v=$VALUE
		echo $sep
		echo $sep
	elif [[ $KEY == "deploy" ]]; then
		deploy=$VALUE
	elif [[ $KEY == "app" ]]; then
		# DSP-APP lives in dsp-api under frontend/, so its docs come with the dsp-api submodule.
		# The app version is recorded in release.mk only.
		echo "DSP-APP ${VALUE}: docs come with the dsp-api submodule"
		echo $sep
	else
		echo "Update submodule dsp-${KEY} ${VALUE}"
		cd dsp/dsp-${KEY}
		echo $(pwd)
		# --tags ensures release tags applied to non-default-branch commits are still fetched.
		git fetch --tags origin
		git checkout ${VALUE}
		cd "${home}"
		git add dsp/dsp-${KEY}
		echo $sep
	fi
done

if [ "${deploy}" = false ]; then
	stop "do not deploy"
else
	# generates images from dot files
	make graphvizfigures

	echo "Deploy version ${v} to github pages now"
	uv run mkdocs gh-deploy --force --no-history --ignore-version --remote-branch gh-pages

	echo $sep
fi
