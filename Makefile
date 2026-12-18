DOTFILES_DIR			:= $(PWD)

.PHONY: fetch tmux_install zsh_install vim_install alacritty_install sway_install fonts_install clean update install ubuntu ubuntu_dep \
	ubuntu_docker kali_docker

fetch:
	@echo '[+] Fetching the repository...'
	git pull origin master
	git submodule init
	git submodule update
	git submodule foreach git pull origin master

tmux_install:
	@echo '[+] Setting up tmux...'
	$(DOTFILES_DIR)/tmux-install.sh

zsh_install:
	@echo '[+] Setting up zsh...'
	$(DOTFILES_DIR)/zsh/install.sh

vim_install:
	@echo '[+] Setting up vim...'
	$(DOTFILES_DIR)/vim/install.sh
	nvim +UpdateRemotePlugins +qa

alacritty_install:
	@echo '[+] Setting up alacritty...'
	mkdir -p $(HOME)/.config/alacritty
	ln -sfn $(DOTFILES_DIR)/alacritty/alacritty.toml $(HOME)/.config/alacritty/alacritty.toml

sway_install:
	@echo '[+] Setting up sway...'
	mkdir -p $(HOME)/.config/sway/config.d $(HOME)/.config/environment.d $(HOME)/.config/fcitx5 \
		$(HOME)/.config/dunst $(HOME)/.config/rofi $(HOME)/.config/swaylock
	ln -sfn $(DOTFILES_DIR)/sway/config.d/40-look.conf $(HOME)/.config/sway/config.d/40-look.conf
	ln -sfn $(DOTFILES_DIR)/sway/config.d/50-keybindings.conf $(HOME)/.config/sway/config.d/50-keybindings.conf
	ln -sfn $(DOTFILES_DIR)/sway/sway-dim $(HOME)/.config/sway/sway-dim
	ln -sfn $(DOTFILES_DIR)/sway/settings $(HOME)/.config/sway/settings
	ln -sfn $(DOTFILES_DIR)/sway/claude-inbox $(HOME)/.config/sway/claude-inbox
	ln -sfn $(DOTFILES_DIR)/sway/paste $(HOME)/.config/sway/paste
	ln -sfn $(DOTFILES_DIR)/sway/slack $(HOME)/.config/sway/slack
	ln -sfn $(DOTFILES_DIR)/sway/scratchpad $(HOME)/.config/sway/scratchpad
	ln -sfn $(DOTFILES_DIR)/wallpaper/orion-sky $(HOME)/.config/sway/orion-sky
	ln -sfn $(DOTFILES_DIR)/sway/shooting-stars $(HOME)/.config/sway/shooting-stars
	ln -sfn $(DOTFILES_DIR)/alacritty/orion.toml $(HOME)/.config/alacritty/orion.toml
	command -v wtype >/dev/null || echo '[!] install wtype: Ctrl+Shift+V paste (alacritty/orion.toml) needs it'
	ln -sfn $(DOTFILES_DIR)/sway/swayidle $(HOME)/.config/sway/swayidle
	# Session programs run as user services that come back if they die
	# (sway/systemd); enabled here, started at the next login (starting them
	# now would run a second copy beside those an older config exec'd).
	for u in $(DOTFILES_DIR)/sway/systemd/*.service; do ln -sfn $$u $(HOME)/.config/systemd/user/; done
	for d in orion- claude-inbox waybar; do mkdir -p $(HOME)/.config/systemd/user/$$d.service.d; \
		ln -sfn $(DOTFILES_DIR)/sway/systemd/orion-restart.conf $(HOME)/.config/systemd/user/$$d.service.d/restart.conf; done
	systemctl --user daemon-reload && systemctl --user enable waybar.service $(notdir $(wildcard $(DOTFILES_DIR)/sway/systemd/*.service))
	ln -sfn $(DOTFILES_DIR)/sway/config.d/90-bar.conf $(HOME)/.config/sway/config.d/90-bar.conf
	ln -sfn $(DOTFILES_DIR)/waybar $(HOME)/.config/waybar
	ln -sfn $(DOTFILES_DIR)/dunst/dunstrc $(HOME)/.config/dunst/dunstrc
	ln -sfn $(DOTFILES_DIR)/rofi/config.rasi $(HOME)/.config/rofi/config.rasi
	ln -sfn $(DOTFILES_DIR)/swaylock/config $(HOME)/.config/swaylock/config
	$(DOTFILES_DIR)/wallpaper/orion-sky
	ln -sfn $(DOTFILES_DIR)/sway/config.d/95-autostart-policykit-agent.conf $(HOME)/.config/sway/config.d/95-autostart-policykit-agent.conf
	ln -sfn $(DOTFILES_DIR)/sway/config.d/90-swayidle.conf $(HOME)/.config/sway/config.d/90-swayidle.conf
	mkdir -p $(HOME)/.config/swappy $(HOME)/Pictures/Screenshots
	ln -sfn $(DOTFILES_DIR)/swappy/config $(HOME)/.config/swappy/config
	ln -sfn $(DOTFILES_DIR)/sway/moshi $(HOME)/.config/sway/moshi
	ln -sfn $(DOTFILES_DIR)/sway/chrome-as $(HOME)/.config/sway/chrome-as
	ln -sfn $(DOTFILES_DIR)/sway/web-search $(HOME)/.config/sway/web-search
	mkdir -p $(HOME)/.config/fuzzel
	ln -sfn $(DOTFILES_DIR)/fuzzel/fuzzel.ini $(HOME)/.config/fuzzel/fuzzel.ini
	mkdir -p $(HOME)/.local/share/applications
	ln -sfn $(DOTFILES_DIR)/applications/moshi.desktop $(HOME)/.local/share/applications/moshi.desktop
	mkdir -p $(HOME)/.config/Thunar
	[ -e $(HOME)/.config/Thunar/uca.xml ] || cp $(DOTFILES_DIR)/thunar/uca.xml $(HOME)/.config/Thunar/uca.xml
	mkdir -p $(HOME)/.config/zathura
	ln -sfn $(DOTFILES_DIR)/zathura/zathurarc $(HOME)/.config/zathura/zathurarc
	# PDFs open in zathura (its PDF plugin's entry is the one that lists the type)
	command -v zathura >/dev/null && xdg-mime default org.pwmt.zathura-pdf-mupdf.desktop application/pdf || true
	mkdir -p $(HOME)/.config/gtk-3.0
	ln -sfn $(DOTFILES_DIR)/gtk-3.0/settings.ini $(HOME)/.config/gtk-3.0/settings.ini
	ln -sfn $(DOTFILES_DIR)/gtk-3.0/gtk.css $(HOME)/.config/gtk-3.0/gtk.css
	ln -sfn $(DOTFILES_DIR)/sway/environment.d/60-input-method.conf $(HOME)/.config/environment.d/60-input-method.conf
	mkdir -p $(HOME)/.config/fcitx5/conf
	ln -sfn $(DOTFILES_DIR)/sway/fcitx5-waylandim.conf $(HOME)/.config/fcitx5/conf/waylandim.conf
	# fcitx5 rewrites its profile, so seed a copy instead of a symlink.
	[ -e $(HOME)/.config/fcitx5/profile ] || cp $(DOTFILES_DIR)/sway/fcitx5-profile $(HOME)/.config/fcitx5/profile

# Ioskeley Mono, terminal build (narrow, no ligatures); pinned and checksummed.
IOSKELEY_VERSION := v2.2.0
IOSKELEY_SHA256  := d33cc93ff6fbab0d65abb07073caacc739fb3469ab5e62eff45c60ec15479899
FONT_DIR         := $(HOME)/.local/share/fonts/IoskeleyMono
# Japanese sans: Zen Kaku Gothic New from Google Fonts' repository, pinned.
ZEN_COMMIT       := ba225958c40ae6268a256861d80355a84b26e535
ZEN_DIR          := $(HOME)/.local/share/fonts/ZenKakuGothicNew

fonts_install:
	@echo '[+] Installing Ioskeley Mono...'
	tmp=$$(mktemp -d) && trap 'rm -rf "$$tmp"' EXIT && \
	curl -fsSL -o "$$tmp/f.zip" https://github.com/ahatem/IoskeleyMono/releases/download/$(IOSKELEY_VERSION)/IoskeleyMono-Term.zip && \
	echo "$(IOSKELEY_SHA256)  $$tmp/f.zip" | sha256sum -c --quiet - && \
	mkdir -p $(FONT_DIR) && unzip -q -o -j "$$tmp/f.zip" 'Normal/Unhinted/*.ttf' -d $(FONT_DIR)
	@echo '[+] Installing Zen Kaku Gothic New...'
	tmp=$$(mktemp -d) && trap 'rm -rf "$$tmp"' EXIT && \
	for w in Light Regular Medium Bold Black; do \
	  curl -fsSL -o "$$tmp/ZenKakuGothicNew-$$w.ttf" https://raw.githubusercontent.com/google/fonts/$(ZEN_COMMIT)/ofl/zenkakugothicnew/ZenKakuGothicNew-$$w.ttf || exit 1; \
	done && \
	(cd "$$tmp" && sha256sum -c --quiet $(DOTFILES_DIR)/fontconfig/zen-kaku-gothic-new.sha256) && \
	mkdir -p $(ZEN_DIR) && cp "$$tmp"/*.ttf $(ZEN_DIR)/
	fc-cache -f $(FONT_DIR) $(ZEN_DIR)
	mkdir -p $(HOME)/.config/fontconfig
	ln -sfn $(DOTFILES_DIR)/fontconfig/fonts.conf $(HOME)/.config/fontconfig/fonts.conf

update:
	git pull origin master
	git submodule update --recursive --remote

install: fetch tmux_install zsh_install vim_install

ubuntu_dep:
	@echo '[+] Installing dependencies for ubuntu...'
	$(DOTFILES_DIR)/dep/ubuntu.sh

ubuntu: ubuntu_dep install

ubuntu_docker:
	docker build -t sirius8117/dotfiles:ubuntu -f=Dockerfile .

kali_docker:
	docker build -t sirius8117/dotfiles:kali -f=dev/kali/Dockerfile .

clean: ## Remove the dot files and this repo
	@echo 'Cleaning dotfiles...'
	rm -rf $(HOME)/.tmux*
	$(DOTFILES_DIR)/zsh/cleanup.sh
	$(DOTFILES_DIR)/vim/cleanup.sh
