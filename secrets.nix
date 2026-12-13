# Required for ragenix to work :(
(builtins.getFlake (toString ./.)).meta.secret_rules

# I checked in the ragenix source, it is using
# nix eval --json --file <THEFILE>
# To get the ruels file. Debug using this command when stuff breaks.
