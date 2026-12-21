# swift-sqlcipher from PureSwift/swift-sqlcipher at 0.1.0, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-sqlcipher";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-sqlcipher";
    rev = "37a25816c4cea90b3bc6f428fc3896b82dc58915";
    hash = "sha256-l9T3sYTF4EWhOP8euDpPsozHU1FaWY0+443ZP8eplXw=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-sqlcipher";
    modules = [
      {
        name = "SQLCipher";
        kind = "c";
        platforms = [ "target" ];
        sources = [ "sqlite" "libtomcrypt" ];
        publicHeadersPath = "sqlite";
        hasLibrary = true;
        cDefines = [
          "SQLITE_DQS=0"
          "SQLITE_THREADSAFE=1"
          "SQLITE_DEFAULT_MEMSTATUS=0"
          "SQLITE_DEFAULT_WAL_SYNCHRONOUS=1"
          "SQLITE_LIKE_DOESNT_MATCH_BLOBS"
          "SQLITE_MAX_EXPR_DEPTH=0"
          "SQLITE_OMIT_DEPRECATED"
          "SQLITE_OMIT_PROGRESS_CALLBACK"
          "SQLITE_USE_ALLOCA"
          "SQLITE_STRICT_SUBTYPE=1"
          "HAVE_ISNAN=1"
          "HAVE_UTIME=1"
          "SQLITE_ENABLE_CARRAY"
          "SQLITE_ENABLE_COLUMN_METADATA"
          "SQLITE_ENABLE_DBSTAT_VTAB"
          "SQLITE_ENABLE_FTS3"
          "SQLITE_ENABLE_FTS3_PARENTHESIS"
          "SQLITE_ENABLE_FTS3_TOKENZIER"
          "SQLITE_ENABLE_FTS4"
          "SQLITE_ENABLE_FTS5"
          "SQLITE_ENABLE_MATH_FUNCTIONS"
          "SQLITE_ENABLE_PERCENTILE"
          "SQLITE_ENABLE_PREUPDATE_HOOK"
          "SQLITE_ENABLE_RTREE"
          "SQLITE_ENABLE_SESSION"
          "SQLITE_ENABLE_SNAPSHOT"
          "SQLITE_ENABLE_STMTVTAB"
          "SQLITE_ENABLE_STAT4"
          "SQLITE_HAS_CODEC"
          "SQLCIPHER_CRYPTO_LIBTOMCRYPT"
          "SQLCIPHER_CRYPTO_CUSTOM=sqlcipher_ltc_setup"
          "SQLITE_EXTRA_INIT=sqlcipher_extra_init"
          "SQLITE_EXTRA_SHUTDOWN=sqlcipher_extra_shutdown"
          "SQLITE_ENABLE_API_ARMOR"
          "SQLITE_ENABLE_MEMORY_MANAGEMENT"
          "SQLITE_ENABLE_UNKNOWN_SQL_FUNCTION"
          "SQLITE_ENABLE_UNLOCK_NOTIFY"
          "SQLITE_MAX_VARIABLE_NUMBER=250000"
          "SQLITE_SECURE_DELETE"
          "SQLITE_USE_URI"
          "SQLITE_HOMEGROWN_RECURSIVE_MUTEX"
          "SQLITE_TEMP_STORE=2"
          "HAVE_GETHOSTUUID=0"
          "HAVE_STDINT_H"
          "DEFAULT_MEMSTATUS_0"
          "DEFAULT_WAL_SYNCHRONOUS_1"
          "DQS_0"
          "ENABLE_CARRAY"
          "ENABLE_COLUMN_METADATA"
          "ENABLE_DBSTAT_VTAB"
          "ENABLE_FTS3"
          "ENABLE_FTS4"
          "ENABLE_FTS5"
          "ENABLE_MATH_FUNCTIONS"
          "ENABLE_PERCENTILE"
          "ENABLE_PREUPDATE_HOOK"
          "ENABLE_RTREE"
          "ENABLE_SESSION"
          "ENABLE_SNAPSHOT"
          "ENABLE_STAT4"
          "ENABLE_STMTVTAB"
          "LIKE_DOESNT_MATCH_BLOBS"
          "MAX_EXPR_DEPTH_0"
          "OMIT_DEPRECATED"
          "OMIT_PROGRESS_CALLBACK"
          "STRICT_SUBTYPE_1"
          "THREADSAFE_1"
          "USE_ALLOCA"
        ];
        headerSearchPaths = [ "libtomcrypt/headers" ];
      }
      {
        name = "SQLiteDB";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SQLCipher" ];
        cDefines = [ "SQLITE_HAS_CODEC" ];
        swiftVersion = "6";
        swiftDefines = [
          "DEFAULT_MEMSTATUS_0"
          "DEFAULT_WAL_SYNCHRONOUS_1"
          "DQS_0"
          "ENABLE_CARRAY"
          "ENABLE_COLUMN_METADATA"
          "ENABLE_DBSTAT_VTAB"
          "ENABLE_FTS3"
          "ENABLE_FTS4"
          "ENABLE_FTS5"
          "ENABLE_MATH_FUNCTIONS"
          "ENABLE_PERCENTILE"
          "ENABLE_PREUPDATE_HOOK"
          "ENABLE_RTREE"
          "ENABLE_SESSION"
          "ENABLE_SNAPSHOT"
          "ENABLE_STAT4"
          "ENABLE_STMTVTAB"
          "LIKE_DOESNT_MATCH_BLOBS"
          "MAX_EXPR_DEPTH_0"
          "OMIT_DEPRECATED"
          "OMIT_PROGRESS_CALLBACK"
          "STRICT_SUBTYPE_1"
          "THREADSAFE_1"
          "USE_ALLOCA"
        ];
        upcomingFeatures = [ "NonisolatedNonsendingByDefault" ];
      }
    ];
  };
}
