# Firebase Studio (Project IDX) workspace configuration
# Opens GroundTruth AI Flutter Android app with Android preview ready.
{ pkgs, ... }: {
  channel = "stable-24.05";

  packages = [
    pkgs.jdk17
    pkgs.unzip
    pkgs.git
  ];

  env = {
    ANDROID_HOME = "$HOME/Android/Sdk";
  };

  idx = {
    extensions = [
      "Dart-Code.flutter"
      "Dart-Code.dart-code"
      "google.gemini-cli-vscode-ide-companion"
    ];

    workspace = {
      onCreate = {
        pub-get = "flutter pub get";
      };
      onStart = {
        check = "flutter doctor -v";
      };
    };

    previews = {
      enable = true;
      previews = {
        android = {
          command = [
            "flutter"
            "run"
            "--machine"
            "-d"
            "android"
            "-d"
            "localhost:5555"
          ];
          manager = "flutter";
        };
      };
    };
  };
}
