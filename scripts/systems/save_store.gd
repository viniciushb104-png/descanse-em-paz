extends RefCounted
## Escrita transacional do expediente e recuperação de um backup válido.
## O formato ConfigFile legado é mantido; backups nunca são sobrescritos com
## um arquivo inválido. A confirmação de Novo jogo limpa todas as cópias.
const SCHEMA_VERSION := 1
const PRIMARY := "user://save.cfg"
const BACKUP := "user://save.cfg.bak"
const TEMP := "user://save.cfg.tmp"

static func valid_config(path: String) -> ConfigFile:
    var config := ConfigFile.new()
    if config.load(path) != OK or not config.has_section("save"):
        return null
    if not config.has_section_key("save", "stage") or not config.has_section_key("save", "money"):
        return null
    return config

static func has_saved_game() -> bool:
    return valid_config(PRIMARY) != null or valid_config(BACKUP) != null or valid_config(TEMP) != null

static func read() -> Dictionary:
    var current := valid_config(PRIMARY)
    if current != null:
        return {"config":current,"recovered":false}
    # Se a substituição foi interrompida, a cópia temporária já validada
    # é mais recente que o backup. Um arquivo incompleto não é aceito.
    for path in [TEMP, BACKUP]:
        var recovery := valid_config(path)
        if recovery != null:
            return {"config":recovery,"recovered":true}
    return {}

static func write(config: ConfigFile) -> Error:
    var result := config.save(TEMP)
    if result != OK:
        return result
    if valid_config(TEMP) == null:
        return ERR_FILE_CORRUPT
    if valid_config(PRIMARY) != null:
        result = DirAccess.copy_absolute(ProjectSettings.globalize_path(PRIMARY),ProjectSettings.globalize_path(BACKUP))
        if result != OK:
            return result
    return DirAccess.rename_absolute(ProjectSettings.globalize_path(TEMP),ProjectSettings.globalize_path(PRIMARY))

static func clear() -> Error:
    # Apagar os arquivos de recuperação antes do principal evita que
    # um backup antigo ressuscite o expediente após a confirmação.
    for path in [TEMP, BACKUP, PRIMARY]:
        if FileAccess.file_exists(path):
            var result := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
            if result != OK:
                return result
    return OK
