#!/bin/sh
set -eu

REPO_ROOT="$PROJECT_DIR/../.."

if [ "${CONFIGURATION:-Debug}" = "Release" ] || [ "${CONFIGURATION:-Debug}" = "Profile" ]; then
  PRIMARY="$REPO_ROOT/target/release/libbindings_flutter.dylib"
  FALLBACK="$REPO_ROOT/target/debug/libbindings_flutter.dylib"
else
  PRIMARY="$REPO_ROOT/target/debug/libbindings_flutter.dylib"
  FALLBACK="$REPO_ROOT/target/release/libbindings_flutter.dylib"
fi

if [ -f "$PRIMARY" ]; then
  SRC_LIB="$PRIMARY"
elif [ -f "$FALLBACK" ]; then
  SRC_LIB="$FALLBACK"
else
  echo "error: libbindings_flutter.dylib not found. Run 'cargo build -p bindings-flutter' first." >&2
  exit 1
fi

DEST_DIR="$BUILT_PRODUCTS_DIR/$FRAMEWORKS_FOLDER_PATH"
DEST_LIB="$DEST_DIR/libbindings_flutter.dylib"

mkdir -p "$DEST_DIR"
cp -f "$SRC_LIB" "$DEST_LIB"
install_name_tool -id "@rpath/libbindings_flutter.dylib" "$DEST_LIB"

SIGN_ID="${EXPANDED_CODE_SIGN_IDENTITY:-}"
if [ -z "$SIGN_ID" ]; then
  SIGN_ID="-"
fi
codesign --force --sign "$SIGN_ID" --timestamp=none "$DEST_LIB"
