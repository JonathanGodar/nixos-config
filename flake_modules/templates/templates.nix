{
  flake.templates = {
    python_sci = {
      path = ./_python_sci;
      description = "Python environment with nix-direnv and essential science packages";
    };

    python_nb = {
      path = ./_python_nb;
      description = "Python environment with nix-direnv and jupyter nb and essential science packages";
    };

    rust = {
      path = ./_rust;
      description = "A basic rust project setup in a way I like.";
    };
  };
}
