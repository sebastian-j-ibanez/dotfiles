# Dotfiles
These are my personal CachyOS dotfiles.

### Setup Instructions

1. Clone repository
```sh
git clone https://github.com/sebastian-j-ibanez/dotfiles.git && cd dotfiles/
```
2. Run install.sh
```sh
./install.sh
```
3. Link the dotfiles. This saves an existing regular `~/.bashrc` as
   `~/.bashrc.pre-dotfiles`. Move any other conflicting files aside first.
```sh
./stow.sh
```
