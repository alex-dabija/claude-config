{ ... }:
{
  perSystem = { self', ... }: {
    checks.package = self'.packages.default;
  };
}
