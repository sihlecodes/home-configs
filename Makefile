INSTALL_DIR ?= ${HOME}

# every dotfile or dotdir in this folder
ALL := $(wildcard .*)

EXCLUDE := .config .git .gitignore .gitmodules . ..
DIRECTORIES := $(filter-out $(EXCLUDE), $(patsubst %/, %, $(wildcard .*/)))

# exclude directories and unwanted files from install
FILES := $(filter-out $(DIRECTORIES) $(EXCLUDE), $(ALL))

.PHONY: all link dot-files dot-directories config-directory bin-directory update pacman tpm

link: dot-files dot-directories config-directory bin-directory done

all: link essential-packages done

dot-files:
# backup existing configuration files
	@$(foreach file, ${FILES}, if [ -h "${INSTALL_DIR}/${file}" ] || { [ -e "${INSTALL_DIR}/${file}" ] && ! [ "${INSTALL_DIR}/${file}" -ef "${file}" ]; }; then mv --backup=numbered "${INSTALL_DIR}/${file}" "${INSTALL_DIR}/${file}.bak"; fi;)

# make hardlinks for each of the configuration files
	@$(foreach file, ${FILES}, [ -e "${INSTALL_DIR}/${file}" ] || [ -h "${INSTALL_DIR}/${file}" ] || ln ${file} ${INSTALL_DIR};)

dot-directories:
# make symlinks for each of the configuration directories
	@$(foreach directory, ${DIRECTORIES}, [ -h "${INSTALL_DIR}/${directory}" ] || ln -s ${PWD}/${directory} ${INSTALL_DIR};)

CONFIG_SOURCE := .config
CONFIG_DESTINATION := $(INSTALL_DIR)/.config

config-directory:
	@mkdir -p "$(CONFIG_DESTINATION)"
	@for source in $(CONFIG_SOURCE)/* $(CONFIG_SOURCE)/.[!.]*; do \
		[ -e "$$source" ] || [ -h "$$source" ] || continue; \
		entry_name=$${source##*/}; \
		destination="$(CONFIG_DESTINATION)/$$entry_name"; \
		absolute_source="$(CURDIR)/$$source"; \
		if [ -d "$$source" ]; then \
			if [ -h "$$destination" ]; then \
				[ "$$(readlink "$$destination")" = "$$absolute_source" ] && continue; \
				rm -f "$$destination"; \
			elif [ -e "$$destination" ]; then \
				mv --backup=numbered "$$destination" "$$destination.bak"; \
			fi; \
			ln -s "$$absolute_source" "$$destination"; \
		else \
			if [ -h "$$destination" ]; then \
				rm -f "$$destination"; \
			elif [ -e "$$destination" ]; then \
				[ "$$destination" -ef "$$source" ] && continue; \
				mv --backup=numbered "$$destination" "$$destination.bak"; \
			fi; \
			ln "$$source" "$$destination"; \
		fi; \
	done

bin-directory:
	@[ -h "${INSTALL_DIR}/mybin" ] || ln -s "${PWD}/bin" "${INSTALL_DIR}/mybin"

update:
	@sudo pacman -Syu

essential-packages: update pacman tpm node

pacman:
	@sudo pacman -S nodejs bash-completion zed neovim

tpm:
	@git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

done:
	@echo DONE :D
