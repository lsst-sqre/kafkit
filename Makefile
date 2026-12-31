.PHONY: help
help:
	@echo "Please use \`make <target>' where <target> is one of"
	@echo "  init       Install for development (includes tox and prek)"

.PHONY: init
init:
	pip install -e ".[aiohttp,httpx,pydantic,aiokafka,dev]"
	pip install -U tox "prek>=0.6" scriv
	prek install
	rm -rf .tox
