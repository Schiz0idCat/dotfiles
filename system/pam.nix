{ config, lib, ... }:
let
  pam = import ../lib/pam.nix { inherit lib; };
  template = builtins.readFile (../etc + "/${config.my.pam.etc}");
  columnWidth = 10;

  padding = type: builtins.substring 0 (columnWidth - builtins.stringLength type) "          ";

  renderLine = type: line: "${type}${padding type} ${line}";

  renderSection =
    type: lib.concatMapStrings (line: "${renderLine type line}\n") config.my.pam.${type};

  sectionNames = [
    "auth"
    "account"
    "password"
    "session"
  ];

  rawLines = lib.concatLists (map (type: config.my.pam.${type}) sectionNames);

  renderedLines = lib.concatLists (
    map (type: map (line: renderLine type line) config.my.pam.${type}) sectionNames
  );

  lineAssertions = lib.concatMap (
    type:
    lib.imap0 (index: line: {
      assertion = pam.validLine line;
      message = "my.pam.${type}[${toString index}] is not a valid PAM fragment";
    }) config.my.pam.${type}
  ) sectionNames;

  text =
    lib.replaceStrings
      [
        "# @@PAM_AUTH@@\n"
        "# @@PAM_ACCOUNT@@\n"
        "# @@PAM_PASSWORD@@\n"
        "# @@PAM_SESSION@@\n"
      ]
      [
        (renderSection "auth")
        (renderSection "account")
        (renderSection "password")
        (renderSection "session")
      ]
      template;
in
{
  options.my.pam = {
    etc = lib.mkOption {
      type = lib.types.str;
      default = "pam.d/greetd";
      description = "Managed /etc path for the greetd PAM configuration";
    };

    auth = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra PAM auth lines contributed by active capabilities";
    };

    account = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra PAM account lines contributed by active capabilities";
    };

    session = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra PAM session lines contributed by active capabilities";
    };

    password = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra PAM password lines contributed by active capabilities";
    };
  };

  config = {
    assertions = [
      {
        assertion = lib.hasPrefix "#%PAM-1.0\n" template;
        message = "${config.my.pam.etc}: missing the #%PAM-1.0 header";
      }
      {
        assertion = lib.hasInfix "# @@PAM_AUTH@@\n" template;
        message = "${config.my.pam.etc}: missing @@PAM_AUTH@@ marker";
      }
      {
        assertion = lib.hasInfix "# @@PAM_ACCOUNT@@\n" template;
        message = "${config.my.pam.etc}: missing @@PAM_ACCOUNT@@ marker";
      }
      {
        assertion = lib.hasInfix "# @@PAM_PASSWORD@@\n" template;
        message = "${config.my.pam.etc}: missing @@PAM_PASSWORD@@ marker";
      }
      {
        assertion = lib.hasInfix "# @@PAM_SESSION@@\n" template;
        message = "${config.my.pam.etc}: missing @@PAM_SESSION@@ marker";
      }
    ]
    ++ lineAssertions;

    my.managedEtc = [ config.my.pam.etc ];
    my.requiredPaths = lib.unique (pam.modulePaths rawLines);

    my.systemPreconditions = lib.optional (renderedLines != [ ]) {
      etc = config.my.pam.etc;
      contains = renderedLines;
      description = "PAM lines contributed by active capabilities";
    };

    environment.etc.${config.my.pam.etc} = {
      inherit text;
      mode = "symlink";
      replaceExisting = true;
    };
  };
}
