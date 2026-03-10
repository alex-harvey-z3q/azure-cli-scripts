# Azure helpers

My collection of Azure helper scripts. These are scripts
that I have written over the years that I find frequently useful.

## manage_secrets.sh

This is a shell script wrapper for AWS Secrets Manager, exposing commonly-needed options in an easy-to-use interface.

```text
▶ manage_kv_secrets.sh -h
Usage: manage_kv_secrets.sh [-h]
Usage: manage_kv_secrets.sh -l
Usage: manage_kv_secrets.sh -l --arn
Usage: manage_kv_secrets.sh -g SECRET_NAME
Usage: manage_kv_secrets.sh -c SECRET_NAME -D SECRET_DESC -s SECRET
Usage: manage_kv_secrets.sh -c SECRET_NAME -D SECRET_DESC -s file://MYSECRET_FILE
Usage: manage_kv_secrets.sh -r SECRET_NAME
Usage: manage_kv_secrets.sh -u SECRET_NAME -s SECRET
Usage: manage_kv_secrets.sh -d SECRET_NAME
Lists (-l), creates (-c), updates (-u), rotates (-r), or deletes (-d) a secret.
```

## manage_parameters.sh

This is a shell script wrapper for AWS System Manager, exposing commonly-needed options in an easy-to-use interface.

```text
▶ manage_parameters.sh -h
Usage: manage-appconfig-kv.sh -n STORE_NAME -l
Usage: manage-appconfig-kv.sh -n STORE_NAME -c KEY -s VALUE [-o]
Usage: manage-appconfig-kv.sh -n STORE_NAME -c KEY -s file://VALUE_FILE [-o]
Usage: manage-appconfig-kv.sh -n STORE_NAME -g KEY
Usage: manage-appconfig-kv.sh -n STORE_NAME -d KEY
Usage: manage-appconfig-kv.sh -h

Lists (-l), creates (-c), gets (-g), or deletes (-d) an App Configuration key-value.

Options:
  -n STORE_NAME   App Configuration store name (required)
  -l              List key-values
  -c KEY          Create/set key
  -g KEY          Get key
  -d KEY          Delete key
  -s VALUE        Value, or file://PATH
  -o              Overwrite if key exists
  -h              Help
```

## License

MIT.
