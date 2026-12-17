# Image update

Lets the owners of a cloned disk get the fixes made since: BFF profiles, launchers, settings and the
emulators published on GitHub.

| File | Where | What |
|---|---|---|
| `image_njz3\Utils\Update-Image.cmd`, `.ps1` | cabinet | updates, shows, undoes, prepares a USB key |
| `New-ImageUpdate.ps1` | development PC | builds the files of an update from a commit; publishes nothing |
| `image-update.json` | development PC | the emulators with the version of the image, what is never delivered |
| `known-emulators.tsv` | development PC | fingerprints of every emulator version shipped; completed at each run, to commit |
| `Test-ImageUpdate.ps1` | development PC | automatic test, on a made-up image in a temporary folder |

## On the cabinet

Double-click `C:\Racecab\Utils\Update-Image.cmd`. The messages are in French on a French Windows, in
English otherwise.

- **First time**, on a disk that does not have it: download `racecab-updater.zip` from the
  [last release](https://github.com/njz3/BFF_gameassets/releases/latest), extract it anywhere, start
  `Update-Image.cmd`. It then installs itself in `Utils` and updates itself.
- **Without Internet**: on another PC, choice 4 fills a USB key. On the cabinet, start
  `Update-Image.cmd` from the key.
- **Undo**: choice 3. The replaced files are in `C:\Racecab\_sauvegardes\update-<date>`, the log in
  `C:\Racecab\_sauvegardes\update.log`.
- **Write filter (UWF)**: turn it off and restart first, the script refuses otherwise.
- **Linked cabinets** must all have the same version.

## What it does with each file

| File on the disk | Action |
|---|---|
| same content as the new version | nothing |
| a content shipped by any earlier image | replaced |
| anything else: changed on this cabinet | kept and listed |
| absent | added (a profile deleted by the user therefore comes back) |
| BFF profile that the image no longer has | left in place and listed |

Line endings do not count. The fingerprint is the git name of the content, so the history of this
repository is the list of what was shipped.

- **Live NVRAM, saves, licence, `set_cab_id.bat`, resolution, network**: never in an update. One
  exception: a file of a `saves_single` / `saves_link_cabN` model already copied in `C:\Racecab\Saves` is
  corrected when it is still exactly an earlier shipped model, so nobody has played on it.
- **Files built by Build-Config** (`TEMPLATE`, `VARIANT`): computed in a scratch folder with the old and
  the new templates. Replaced when the file in place is the old result, kept otherwise. Build-Config is
  never run on the image.
- **BFF panel**: recognised by the files that differ between the panels; asked when in doubt.
- **Emulators**: replaced as a whole, solo and link. A version that was never shipped is kept, with the
  files that go with it.

## Publishing an update

1. Publish the release of each emulator, then set its `version` and `archive` in `image-update.json`.
   An emulator whose archive is not published, or differs from the local one, is held back with a warning.
2. Commit the image, change log included: the cabinets show its last entry.
3. Build, from the commit:

   ```powershell
   .\New-ImageUpdate.ps1 -ReleasesDir <folder of the emulator archives> -Out <empty folder>
   ```

4. Try it on a cabinet from that folder: `Update-Image.cmd -Source <folder> -Check`, then without `-Check`.
5. Commit `known-emulators.tsv` and run the `gh release create` command that the script prints. The
   cabinets read the **latest** release of this repository: any other kind of release must be created
   with `--latest=false`.

`New-ImageUpdate.ps1` writes the image version into the published `Update-Image.ps1` (`$IMAGE_VERSION`,
`dev` in the repository). `Update-Image.cmd --version` prints it: `Update-Image 2026.12.17 (64-bit)`. A copy
older than the image it is given hands over to the copy of that image, which updates everything, itself
included.

## Not covered yet

MAME, Keisho, Flycast, AttractPlus (no release yet) and BackForceFeeder (an installer). Files removed from
the image stay on the disks. The archives are checked against the list of versions, itself protected by
HTTPS and the GitHub account only: it is not signed.
