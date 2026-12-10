# flutter_secure_storage_linux patches

Two fixes for the Linux implementation of
[flutter_secure_storage](https://github.com/juliansteenbakker/flutter_secure_storage),
written against `flutter_secure_storage_linux` **4.0.0-beta.1** (pub.dev).
Not applied to Vextera builds; prepared for an upstream pull request.

The plugin keeps all keys in one keyring item as a JSON blob, and every write
is read blob, change one key, store blob. In Extera Next with two accounts, a
successful ~6 KB store was followed by a read returning an existing item with
an empty secret. The next write then stored a blob holding only its own key,
dropping `database_password`, and every account was lost on the next start.
Why the item reads back empty is still unknown; it did not reproduce outside
the app.

1. `0001`: an existing item with an empty secret is reported as
   `KeyringItemCorrupted` instead of being read as `{}`, so reads fail and
   writes no longer replace the whole blob. `deleteAll` still recovers.
2. `0002`: `storeToKeyring` reads the secret back after storing, retries once
   and throws `KeyringStoreNotPersisted` if it still does not match.

Both are covered by new tests in `linux/test`. The 4.0.0-beta.1 suite plus
the new tests (29 passed, 1 skipped by design) ran against gnome-keyring 46.1
and libsecret 0.21.4 in a private D-Bus session. Without the patches, the
corruption tests fail: the plugin silently overwrites the empty item.

Not covered: the schema-name bug (dangling `the_schema.name`) is already fixed
in 4.0.0-beta.1.

## Applying

The patches use paths relative to the package. In the upstream monorepo:

```sh
git am --directory=flutter_secure_storage_linux patches/flutter_secure_storage_linux/*.patch
```

## Draft issue

> **Linux: an empty keyring item makes the next write drop all other keys**
>
> `SecretStorage::readFromKeyring()` treats an existing item whose secret is
> an empty string the same as "no data" and returns `{}`. Since every write
> is read-modify-write on one blob, the next `write` stores a blob holding
> only the key being written; all other keys are gone. We hit this in a
> Matrix client with two accounts: right after a successful ~6 KB store, the
> next lookup returned the item with a 0-byte secret (gnome-keyring 51.1,
> libsecret 0.21.8, KDE), and the following write dropped the database key.
> We could not find out why the item reads back empty, and could not
> reproduce it outside the app.
>
> A cleared store is `{}` and the plugin never stores `""`, so an empty item
> means lost content. Proposed: fail closed on an empty item and verify each
> store by reading it back (patches attached / PR).
