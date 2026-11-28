{ home, linkFiles }:
{
  manifest = {
    version = 3;
    files = linkFiles {
      source = "personal";
      directory = home;
    };
  };
}
