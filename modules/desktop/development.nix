{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  ...
}:

{
  # Tooling for JVM/Kotlin backend work and the local Kubernetes cluster
  # (mini-exchange project). JDK, Gradle and Kotlin are not installed here on
  # purpose: each project pins them in its own flake devShell via direnv, so
  # JAVA_HOME can be 21 there while staying 17 system-wide for React Native.
  environment.systemPackages = with pkgs; [
    # IDE — unified IntelliJ IDEA distribution (Community edition was discontinued)
    jetbrains.idea

    # Database GUI (Postgres and anything else with a JDBC driver)
    dbeaver-bin
    postgresql_17 # psql client only; no server is enabled

    # Local Kubernetes — k3d runs k3s nodes as containers on the Docker daemon
    k3d
    kubectl
    kubernetes-helm
    k9s
    kubectx # kubectx + kubens
    stern # tail logs across pods

    # Kafka from the host shell without docker exec
    kcat
  ];
}
