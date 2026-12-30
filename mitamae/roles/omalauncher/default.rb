execute 'mise use -g ghq@latest' do
  not_if 'mise which ghq'
end

repo = dotfiles_dir
execute 'bash script/omalauncher.sh' do
  cwd repo
end
