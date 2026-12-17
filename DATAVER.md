# Descent 1 data versions: what differs, how the ports load it, what we need

Sources: ours = ud1/ of this repository, theirs = D1X-Rebirth, DXX-Redux, DXX-Retro and Chocolate Descent (rebirth, redux, retro, choco below).
"verified" = measured on a local copy of the 1.5 data.
No shareware or registered 1.0 data exists locally; facts about them come from port code (named) and are marked.
retro and redux have identical text.c, mission.c, titles.c, songs.c, gamemine.c, bmread.c (diff = 0 lines); piggy.c differs by 11 lines.

## 1. Releases

| Release | descent.hog | descent.pig | pig starts with | property tables | sounds | levels | descent.txb strings |
|---|---|---|---|---|---|---|---|
| Shareware 1.0-1.2 | 2365676 | 2529454 (5092871 "before RLE") | N_bitmaps (Pigdata_start=0) | bitmaps.bin, `@` lines = registered only | ADPCM compressed | 7 x level%02d.sdl, old compiled mine format | >= 514 (rebirth N_TEXT_STRINGS_MIN) |
| Shareware 1.4 | 2339773 | 2509799 | same | same | same | same | same |
| Registered 1.0 | 7261423 | 4520145 (7640220 "before RLE") | N_bitmaps (Pigdata_start=0) | bitmaps.bin (rebirth d96665375 message: "Descent 1 v1.0 ships `bitmaps.bin`"; hog or loose not stated) + .pof models (rebirth 765b8fc0b: boss02.pof) | 8 bit raw | 27+3 .rdl | < 621 (rebirth db1e4e226 message; count unknown) |
| Registered 1.4, 1.4a, 1.5 | 6856701 (6856183 "different patch-way") | 4920305 | int Pigdata_start | in pig, then GameBitmapXlat[1800] | 8 bit raw | 27+3 .rdl | 621 (verified) |

Sizes: rebirth common/main/mission.h `enum class descent_hog_size`, common/main/piggy.h `enum class descent1_pig_size`;
same numbers in redux/retro d1/main/mission.h, piggy.h.
Registered 1.4/1.4a/1.5 share one size per file in all ports; whether their contents differ is not known from code.
Registered 1.0 has no weapon type 29 (robot smart blob): rebirth similar/main/laser.cpp create_smart_children comment
"Shareware & reg 1.0 do not have their own Smart structure for bots. It was introduced in 1.4".
Registered 1.0 hog patched to 1.5 ("DREG15") keeps a truncated descent.sng: 12 entries, 422 bytes (rebirth e60fadff9, 473336121;
fact: the first 12 lines of the 1.5 descent.sng are 421 bytes with CR/LF, verified; guess: the 422nd byte is a 0x1A).


## 2. Differences: our assumption, port solutions, best model

D1 pig layout (piggy.c piggy_init)
- Ours always reads a header: `cfread( &Pigdata_start, sizeof(int), 1, Piggy_fp ); { bm_read_all( Piggy_fp ); cfread( GameBitmapXlat, sizeof(ushort)*MAX_BITMAP_FILES, 1, Piggy_fp ); }`
  Shareware / 1.0 pig: first int is N_bitmaps, so all tables are garbage.
- rebirth similar/main/piggy.cpp properties_init: `switch (descent1_pig_size{piggy_size})` -> shareware sizes `PCSharePig = true; Pigdata_start = 0;`,
  1.0 sizes `Pigdata_start = 0;`, unknown size `Warning_puts("Unknown size ...")` then treated as 1.5; returns
  load_method shareware / use_gamedata_read_tbl / skip_gamedata_read_tbl. The tables come from text when BITMAPS.TBL or
  bitmaps.bin exists (`!PHYSFS_exists("BITMAPS.TBL") && !PHYSFSX_exists_ignorecase(bitmaps_bin_basename)` else properties_read_cmp).
  For 1.0 this is the only way: d96665375 message says a 1.0 run that misses bitmaps.bin reads "broken fallback data" from the pig
  and crashes (`end 3351824328 past ... end 85 "Polygon_models"`); the earlier 5c514df21 had made the name case exact.
  No pig: falls back to BITMAPS.TBL/BIN (`Error("Cannot find ... or BITMAPS.TBL")` if neither).
- redux/retro d1/main/piggy.c properties_init: same switch, returns PIGGY_PC_SHAREWARE / 1 / 0; unknown size silently = 1.5
  (redux 176afb7 "assume it's a modified retail pig", reverting fc6bbb2 which had set PCSharePig=1 for unknown sizes).
- choco main_d1/piggy.cpp: no size check (1.5 only). rebirth's other pig size switches (piggy.cpp near lines 1335, 1417, 1985, 2179)
  are Mac pigs or D2 code reading D1 data; nothing D1-native.
- Best model: rebirth (the switch plus load_method), done in C like redux.

Tables for shareware and 1.0 (bmread.c, removed from our tree in commit 0006f4e "Remove the rest of the level editor")
- Ours: no parser. Our old ud1/main/bmread.c (in the tree before the commit "Remove the rest of the level editor") had it
  under `#ifdef EDITOR`: bm_init_use_tbl opens "BITMAPS.TBL" else "BITMAPS.BIN" (decodes each line),
  `if (arg && arg[0] == '@') { arg++; Registered_only = 1; }`, and `#ifdef SHAREWARE if (Registered_only) {...}` skips
  registered-only bitmaps/sounds/robots (`Robot_info[N_robot_types].model_num = -1;`)/weapons. Exit models come from
  `$OBJECT ... type=exit` (bm_read_object, `type = OL_EXIT`), no separate token.
- Our old bm_read_sound always reads two numbers: `sound_num = get_int(); alt_sound_num = get_int();`. rebirth similar/main/bmread.cpp
  bm_read_sound (D1): `pc_shareware ? read_sound_num : get_int()` - shareware $SOUND lines carry one number (3a188fa14 turned an
  `#ifdef SHAREWARE alt_sound_num = sound_num;` of d1x into the flag; 4d54e575a only renamed variables).
- rebirth 3a188fa14 bm_read_hostage_face: `if (!pc_shareware)` around ab_load of the face clip (shareware has no faces).
  Ours: HOSTAGE_FACES is not defined (hostage.h `//#define HOSTAGE_FACES 1`), so only the parser must not ab_load faces in shareware.
- rebirth gamedata_read_tbl: `if (arg && arg[0] == '@') { arg++; skip = pc_shareware; }` (run-time instead of #ifdef);
  bm_load_sub first tries `piggy_find_bitmap(fname)` so pig bitmaps are used (ours too, same code).
  f4ec76d74: bogus sound registered with in_file=1 so piggy_close does not free a non-malloc'd pointer (shareware).
  765b8fc0b: 1.0 boss02.pof has gun id 4 with n_guns 4 (Assert relaxed). rebirth HEAD polyobj.cpp read_model_file also
  clamps `r->n_guns = std::min<uint8_t>(n_guns, MAX_GUNS)`, checks n_models against MAX_SUBMODELS, reads at most the buffer size.
  Ours read_model_file has only Asserts (`Assert(r->n_guns <= MAX_GUNS);`, `r->gun_submodels[id] = ...` unchecked, `Assert(ifile->size <= MODEL_BUF_SIZE)`);
  id 4 < MAX_GUNS 8 stays in bounds. read_model_file is unreachable today (only caller endlevel.c under `#ifdef STATION_ENABLED`).
- The `$EXIT` token with `if (pc_shareware) bm_read_exitmodel();` in rebirth bmread.cpp is inside a DXX_BUILD_DESCENT==2 block (from d2x 05a190454); not D1.
  rebirth bm.cpp load_exit_models (exit.ham, exit01.pof) is D2 too.
- Best model: our own old bmread.c (same code base), with rebirth's run-time pc_shareware flag, one-number $SOUND, no faces, f4ec76d74.

Shareware sounds (piggy.c piggy_init / piggy_read_sounds)
- Ours reads `sndh.length` raw bytes: `temp_sound.length = sndh.length;`, `cfread( snd->data, snd->length, 1, Piggy_fp );`; no decompression.
- rebirth d1x-rebirth/main/snddecom.cpp sound_decompress (ADPCM, 1 byte in -> 2 bytes out); piggy.cpp properties_init
  `retval.SoundCompressed[Num_sound_files] = sndh.data_length; sndh.length = sndh.data_length << 1;` (ab67af609: declared length too small
  for some shareware sounds), store before piggy_register_sound (b003531c6); load_sound_bytes_from_file reads data_length bytes and decompresses.
  All D1 sounds play at 11025 Hz (`.freq{sound_sample_rate::_11k}`), ours: arch/sdl/digi.c `digi_driver_rate = 11025` - nothing to change.
  (rebirth bb57521ef 11 kHz switch is d2x read_hamfile, D2 only.)
- Best model: rebirth HEAD (redux/retro still use sndh.length -> heap overflow, see 3).

Missing sounds (arch/sdl/digi.c digi_xlat_sound)
- Ours `return Sounds[soundno];` returns 255 for undefined slots; shareware has many more of them.
- rebirth 0a4c6eef5 / redux digiobj.c: `if (Sounds[soundno] == 255) return -1;`. Already candidate in cand/state-group-19.jsonl.

Shareware sound numbers (sounds.h)
- Ours fixed: `SOUND_GOOD_SELECTION_PRIMARY 153`, `SOUND_GOOD_SELECTION_SECONDARY 154`, `SOUND_CHEATER 200`.
- rebirth common/main/sounds.h: `(PCSharePig ? SOUND_ALREADY_SELECTED : ..._FULL_DATA)` for both selections (155 in our sounds.h)
  and `SOUND_CHEATER (PCSharePig ? SOUND_BAD_SELECTION : SOUND_CHEATER_FULL_DATA)` (156) (5d1cf695e, condition fixed in df5910329).
  redux sounds.h the same numbers.

Text (text.c load_text)
- Ours: `if (!tptr) Error("Not enough strings in text file - expecting %d, found %d",N_TEXT_STRINGS,i);` -> shareware stops at start.
- rebirth similar/main/text.cpp parse_blob_as_text_strings: for i >= N_TEXT_STRINGS_MIN (514) missing strings come from
  `extra_strings[]` (107 English texts = 1.5 indices 514..620; extra_strings[0] "done" = index 514),
  `Text_string[i - 1] = extra_strings[i - N_TEXT_STRINGS_MIN - 1]; Text_string[i] = extra_strings[i - N_TEXT_STRINGS_MIN];`
  replaces the empty string after the last newline. Indices 0..513 are assumed identical.
  redux d1/main/text.c load_text: same; redux text.h also has dxx_gettext() with English defaults under USE_BUILTIN_ENGLISH_TEXT_STRINGS.
  Best model: rebirth (identical logic, C in redux).
- rebirth text.cpp `case 116: if (!d_stricmp(ts, "SPREADFIRE")) ts[6] = 0;` (since d1x import): index 116 is "Spreadfire" in 1.5
  (verified), so this is a rebirth layout choice, not a data difference.
- choco ea53739 accepts `\y` in text files only `#if defined(__APPLE__) && defined(__MACH__)` (host build issue, not data).

Built-in mission (mission.c load_mission, build_mission_list)
- Ours: `Last_level = BIM_LAST_LEVEL;` (27), `sprintf(Level_names[i], "LEVEL%02d.RDL", i+1);`, secret table 10/21/24,
  `#define BIM_BRIEFING_FILE "briefing.tex"`, `"endreg.tex"`, name fixed `strcpy(Mission_list[0].mission_name,"Descent: First Strike");`.
  .MSN missions already support `hog =`, `briefing =`, `ending =` (mission.c load_mission).
- rebirth similar/main/mission.cpp load_mission_d1: switch on hog size: shareware `allocate_shareware_levels(7, 0)` (level%02u.sdl,
  briefing.txb, ending.txb); else 27/3,
  briefing.txb, endreg.txb. get_d1_mission_name_from_descent_hog_size: "Descent Demo". redux d1/main/mission.c load_mission_d1: same.
- Best model: built-in mission per detected version as redux (C, plain sprintf), detection by file presence (level01.sdl)
  as fallback for unknown sizes.

Briefings and endings (titles.c)
- Ours: one table, shareware part by `#ifndef SHAREWARE`; `do_end_game` picks `#ifdef SHAREWARE do_shareware_end_game()` (file "ending.tex"
  -> falls back to .txb, screen 0x7f) else registered (Ending_text_filename, screens 0x7e). The end01.pcx SHAREWARE_ENDING_LEVEL_NUM
  entry is outside the #ifndef, so it is in our build.
- Our shareware subset: `{"brief03.pcx", 6, 10, ...}, {"merc01.pcx", 6, 11, ...}, {"merc01.pcx", 7, 12, ...}`.
  rebirth similar/main/titles.cpp D1_Briefing_screens_share: brief03 6/10, merc01 6/10, merc01 7/11, end01 (f28f9a07e added the brief03
  line; made by testing per commit messages; unverified here). Chosen by hog size (get_d1_briefing_screens), MAX_BRIEFING_SCREEN
  from the chosen table. do_end_briefing_screens: ending.txb -> 0x7f + briefing song, else 0x7e.
- Best model: rebirth's tables + ending choice by file name (no need for a version flag).

Order form and menu (inferno.c show_order_form, menu.c create_main_menu)
- Ours: `#ifdef SHAREWARE strcpy(exit_screen, "order01.pcx"); #else strcpy(exit_screen, "warning.pcx");`; menu `#ifdef SHAREWARE
  ADD_ITEM(TXT_ORDERING_INFO,MENU_ORDER_INFO,-1);`.
- redux d1/main/titles.c show_order_form: warning.pcx if it exists, else apple.pcx (Mac), else order01.pcx; menu.c
  `if (!PHYSFSX_exists("warning.pcx",1)) ADD_ITEM(TXT_ORDERING_INFO,...)`. rebirth removed the order form (ddcf8c179).
- Best model: redux (file presence, skip apple.pcx).

Songs (songs.c songs_init)
- Ours: `Error( "Couldn't open descent.sng" );` when absent (shareware, per rebirth 3a188fa14 which added the default list); reads every non-empty line.
- rebirth 3a188fa14/6aa381928 (and redux songs.c): no descent.sng -> built-in list descent/briefing/credits/endlevel/endgame.hmp + level songs
  probed as game%02d.hmp (i+1), then game%d.hmp (i), stop at the first missing one.
  e60fadff9: 12-entry descent.sng of a 1.0 hog patched to 1.5 -> append game08..game22 with their banks (rickmelo/rickdrum for 08,
  intmelo/intdrum for 11,13,14,18,21, hammelo/hamdrum for 22, else melodic/drum: equal to lines 13-27 of the 1.5 descent.sng, verified);
  473336121 (rebirth) / redux add the size check `if (i==12 && PHYSFSX_fsize("descent.sng")==422)`; rebirth HEAD drops the bank names (its song entries have only a filename).
  b4ab453ce: 1.5 descent.sng last line is the single byte 0x1A (verified; our cfgets returns NULL at EOF and drops a last line
  without newline, so we never see it).
- Ours copes with a short sng (songs_play_level_song `n_level_songs = Num_songs - SONG_LEVEL_MUSIC`) by wrapping: the patched
  hog then rotates 7 level songs (fault, see verified/dataver.jsonl).
- Best model: redux (size-checked) with the bank names of e60fadff9 (our digi_play_midi_song takes melodic/drum bank files).

Levels (gamemine.c, gamesave.c, gameseq.c)
- Ours: `int New_file_format_load = 1;` and `#ifndef SHAREWARE if (New_file_format_load) return load_mine_data_compiled_new(LoadFile);`;
  the old reader is still present and equals redux's old-format branch. gameseq.c LoadLevel: `#ifdef SHAREWARE sprintf(t, "LEVEL%02d.SDL", level_num);`.
- rebirth gamemine.cpp / redux gamemine.c load_mine_data_compiled: `if (!strcmp(strchr(Gamesave_current_filename, '.'), ".sdl")) New_file_format_load = 0;`
  (one function with both branches). Already candidate (gamemine.c dataver). choco 71de249/1bc27b4: shareware mine reader "later", version check dropped.
- Endlevel data: ours load_endlevel_data already returns when level 1 has no .END/.TXB (`if (level_num==1) { return; }`), as rebirth 88403fbfd.
- Best model: redux, with a NULL check on strchr.

Demos (newdemo.c)
- Ours: `#ifdef SHAREWARE #define DEMO_VERSION 5` / `DEMO_GAME_TYPE 1` and ~15 #ifdef SHAREWARE read/write differences;
  newdemo_read_demo_start rejects `if (version < DEMO_VERSION)` / `if (game_type != DEMO_GAME_TYPE)`.
- rebirth similar/main/newdemo.cpp (shareware reading added in d57c2981c, moved in d447d02a1): `#define DEMO_VERSION_SHAREWARE 5`, `static int shareware`,
  set from the file's version byte; differences: no boss cloak byte, energy/shield events without old value, ND_EVENT_PLAYER_WEAPON
  without old weapon byte, team/score/mission name skipped, "shift all bytes up by one" fix-up after the header (1.0 vs 1.1),
  EOF trailer read at -10 / seek -2 instead of +11. redux newdemo.c the same.
- Best model: rebirth newdemo (only read side needed; record only our own version).

Pilot files (playsave.c read_player_file)
- Ours: `len = (info.saved_game_version == 4)?SHAREWARE_MAX_MESSAGE_LEN:MAX_MESSAGE_LEN;`. Version 4 (shareware 1.0-1.2) is handled,
  but our own source writes version 7 (`#define SAVED_GAME_VERSION 7`, unconditional) with `#ifdef SHAREWARE #define MAX_MESSAGE_LEN 25`
  (multi.h), so a shareware build of this code base (guess: shareware 1.4) writes v7 pilots with 25 byte macros; ours reads 35.
- rebirth similar/main/playsave.cpp / redux playsave.c read_player_file: shareware_file from version 4, or for 7 from the size
  `player_file_size - sizeof(hli)*NHighestLevels == 2212 - sizeof(saved_games)` (shareware) / `2252 - ...` (registered); unknown
  size -> "Error invalid or unknown playerfile-size"; `len = shareware_file? 25:35;` (7df6125eb, 950a373f4; version 8 and the
  "+2*sizeof(int)" cases are rebirth's own formats). With our layout: registered v7 = 512 + 10*n bytes, shareware v7 = 472 + 10*n
  (computed from save_info 20 + hli 10*n + macros 4*35/4*25 + kconfig 7*50 + 2).
- Best model: rebirth's size test for version 7, written against our struct sizes.

Savegames (state.c)
- state.c is `#ifndef SHAREWARE` (rebirth 7df6125eb/90c02b1ea also
  made shareware use the registered save code). Savegames store the 9 byte mission filename (`fwrite( &Mission_list[Current_mission_num], sizeof(char)*9, 1, fp );`).


Gameplay differences kept under #ifdef SHAREWARE in our tree (ai.c boss gating `init_boss_segments(Boss_gate_segs...)`,
fireball.c `compute_segment_center` vs random point, laser.c/fireball.c/powerup.c plasma/smart, weapon.c `NUM_SHAREWARE_WEAPONS`,
gauges.c weapon names and demo records, menu.c order info and load menu, gameseq.c coop starts and save between levels, inferno.c exit screen).
- rebirth 88403fbfd removed all SHAREWARE code; with shareware data it keeps registered logic plus: weapon.cpp
  reject_shareware_weapon_select_impl (`if (PCSharePig) if (weapon_num >= 3)`), gauges.cpp hides key icons `if (!PCSharePig)` (ca4d5b426,
  pig has no icons), sounds.h substitutes (above), laser.cpp create_smart_children
  `blob_id = ((N_weapon_types<ROBOT_SMART_HOMING_ID)?(PLAYER_SMART_HOMING_ID):(ROBOT_SMART_HOMING_ID))` (bf23430dd as a laser.h macro, 0df40b1e7;
  covers registered 1.0 too); ours `create_homing_missile(objp, -1, ROBOT_SMART_HOMING_ID, make_sound);` would hit
  Laser_create_new `if ( (weapon_type<0) || (weapon_type>=N_weapon_types) ) weapon_type = 0;` = laser blobs.
  polyobj.c draw_polygon_model `if (model_num < 0) return;` (c3f23bcb5, registered-only robots have model_num -1 with shareware data).
- choco main_d1 keeps the original #ifdef SHAREWARE (no run-time support); its shareware work (2d40958, 6e63e1d, 8aa4272 ...) is D2 only.

## 3. What the ports do wrong or do not support
- redux/retro piggy.c: shareware `temp_sound.length = sndh.length` while sound_decompress writes 2*data_length bytes -> heap overflow of SoundBits
  (fixed only in rebirth ab67af609; rebirth's own b003531c6 fixed a regression of the same store).
- rebirth/redux gamemine: `strchr(Gamesave_current_filename, '.')` NULL for a name without '.' -> strcmp(NULL) crash.
- redux/retro titles.c: `#define Briefing_screens ((PHYSFSX_fsize("descent.hog")==...)` stats the hog on every access (cost only).
- Detection only by exact file size: a repacked or differently patched hog/pig falls into the default (rebirth warns, redux silent).
- rebirth text extra_strings assume indices 0..513 of every release match 1.5; 1.0 registered unverified.
- rebirth dropped shareware gameplay rules (boss gating etc.), so shareware data does not play like the shareware executable.
- rebirth removed show_order_form (ddcf8c179); the shareware exit screen exists only in redux.
- choco: no D1 shareware/1.0 loading at all.
- None validate the RLE size of a pig bitmap or the counts in the pig (see candidates); rebirth HEAD checks `N_sounds <= MAX_SOUNDS`.

## 4. Work items for our code (in order, small steps)
1. cfile.c: add `int cfile_hog_size(void)` (size of DESCENT.HOG) and keep cfexist; new ud1/main/dataver.c/.h with
   `enum { DV_REG15, DV_REG10, DV_SHARE }` set once in inferno.c before load_text: hog size table from rebirth mission.h,
   fallback by content: cfexist("level01.sdl") -> shareware, pig first int < MAX_BITMAP_FILES -> table-less pig.
2. text.c load_text: accept 514..620 strings, fill the rest from a static English array (copy of 1.5 strings 514..620, as rebirth extra_strings).
3. mission.c load_mission/build_mission_list: built-in mission per DV_* (names, Last_level, secret table, briefing/ending file, mission name).
4. titles.c: second briefing table for shareware; ending screens chosen by Ending_text_filename (endsat/ending -> 0x7f, else 0x7e);
   replace #ifdef SHAREWARE in do_end_game by the file name rule + show_order_form for DV_SHARE;
   inferno.c show_order_form: warning.pcx if cfexist else order01.pcx; menu.c ORDER_INFO item when warning.pcx is absent (redux).
5. songs.c: built-in list when descent.sng is missing (game%02d then game%d probing); the 12-entry (size 422) fix-up with e60fadff9 banks.
6. gamemine.c: New_file_format_load from the level file name (".sdl" -> 0) with NULL check; drop the #ifndef SHAREWARE around both readers;
   gameseq.c LoadLevel: drop the #ifdef SHAREWARE level name (Level_names from step 3 already says .sdl).
7. piggy.c piggy_init: switch on pig layout: Pigdata_start=0 and no bm_read_all for shareware/1.0;
   bounds checks (candidates). bm.c bm_init: call the table parser when needed (1.0: bitmaps.bin must exist, else Error, per d96665375).
8. Restore bmread.c from the tree before the commit "Remove the rest of the level editor", without EDITOR (only the table parser and its helpers; drop texpage/editor includes), Registered_only acts when
   DV_SHARE (run-time), $SOUND one number when DV_SHARE, no hostage face ab_load when DV_SHARE, register the bogus sound as in-file
   (rebirth f4ec76d74), init_endlevel as in bm_init. polyobj.c read_model_file becomes reachable: add the rebirth HEAD checks
   (file size vs MODEL_BUF_SIZE, n_models, n_guns <= MAX_GUNS, gun id < MAX_GUNS, SOBJ index, anim n_frames).
9. Port snddecom.c (rebirth d1x-rebirth/main/snddecom.cpp, plain C in redux d1/main/snddecom.c) and the shareware branch of
   piggy_read_sounds with length = 2*data_length.
10. arch/sdl/digi.c digi_xlat_sound: 255 -> -1 (existing candidate).
11. Shareware gameplay hooks from rebirth: weapon.c select reject (>=3), gauges.c key icons, sounds.h substitutes (155/155/156),
    laser.c create_smart_children blob id by N_weapon_types (also DV_REG10), polyobj.c draw_polygon_model model_num < 0.
    Then decide per #ifdef SHAREWARE gameplay block: turn into `if (Data_version==DV_SHARE)` (original shareware behaviour) or delete (rebirth behaviour).
12. newdemo.c: read shareware demos (version 5, game type 1) at run time; keep writing our version only.
13. playsave.c read_player_file: version 7 shareware/registered by file size (472/512 + 10*n), 25 or 35 byte macros, unknown size = error.
14. Last: remove `#ifdef SHAREWARE` limits (piggy.h MAX_BITMAP_FILES 1500, polyobj.h MAX_POLYGON_MODELS, multi.h MAX_MESSAGE_LEN) once nothing needs them.

## 5. Endian points for the m68k port (all little endian on disk)
- cfile.c cfile_init_hogfile: `fread( &len, 4, 1, fp )`.
- piggy.c: Pigdata_start, N_bitmaps, N_sounds, DiskBitmapHeader.offset (int at byte 13, struct is packed, 17 bytes), DiskSoundHeader length/data_length/offset,
  GameBitmapXlat (ushort[1800]), RLE `zsize` in piggy_bitmap_page_in (also copied into the cache and read back by the RLE code).
  rebirth reads them with DiskBitmapHeader_read/DiskSoundHeader_read and PHYSFSX_readInt/readSLE16.
- bm.c bm_read_all: every field of tmap_info, vclip, eclip, wclip, robot_info, jointpos, weapon_info, powerup_type_info, polymodel,
  player_ship, bitmap_index arrays, ints and fix (`cfread( TmapInfo, sizeof(tmap_info), MAX_TEXTURES, fp );` ...); must become field reads
  like rebirth bm.cpp properties_read_cmp / choco bm_read_all. Polygon model_data is little-endian bytecode: rebirth swaps it at load
  (3a188fa14 polyobj.c `swap_polygon_model_data(pm->model_data)` under WORDS_BIGENDIAN).
- polyobj.c read_model_file (needed for 1.0/shareware .pof): pof_read_int/short and memcpy of vectors/angvecs -> per-field reads
  (rebirth 3a188fa14 pof_read_vecs/angvecs, HEAD GET_INTEL_INT/SHORT).
- bmread.c: text only (no endian issue).
- snddecom: byte based, fine. Sounds are 8 bit unsigned, fine.
- gamemine.c: all cfread of short/ushort/int/vms_vector; gamesave.c read_short/read_int/read_fix are native cfread, plus raw struct reads
  of Walls, ActiveDoors, control center triggers, matcen_info (existing dataver candidate).
- 2d/font.c gr_init_font: file_id, datasize and the whole grs_font header read raw; ft_widths shorts, ft_kerndata; pointers stored as offsets.
- 2d/pcx.c PCXHeader shorts; iff/iff.c (bbm) is big endian on disk already (check its readers are byte based).
- newdemo.c: nd_read_short/int/fix are `newdemo_read(s, 2, 1);` native; rebirth global swap_endian + SWAPSHORT/SWAPINT in nd_read_*,
  newdemo_swap_endian() rewrites a whole demo.
- state.c: `fread( &version, sizeof(int), 1, fp );` and raw Objects/Walls/... structs; rebirth 70bbac21b detects a swapped file by
  `(version & 0xffff0000)` and reads every field with PHYSFSX_readSXE32/16 and *_read_n_swap helpers.
- playsave.c: save_info (int id, shorts, ints), hli, kconfig bytes read raw; the size test of work item 13 must use the disk sizes.
- text.c/titles.c/songs.c/mission.c: text, fine.
