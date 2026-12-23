# Byte order: places in ud1/ that depend on it

The game data is little-endian, the m68k is big-endian. Line numbers are those of commit b808963. The list comes from
reading all C files and was compared with DATAVER.md, REVIEW.md, the Mac release of Descent 1, the Descent 2 source,
ADescent (Amiga), D1X, D2X and Rebirth.

## Rules

- Levels, pig, hog, pilots, scores, demos and network packets stay little-endian, as on the PC.
- Savegames are written in the byte order of the machine. A savegame of the other byte order is refused.
- In memory everything has the byte order of the machine: converted once after reading and once before writing.
- 1 or 2 bytes that belong into an int or fix are read into a variable of their own size first.
- A short that can be negative stays signed when it is converted.
- shortpos (main/gameseg.c) is used by demos and packets: whoever reads or writes it converts it.
- turnroll and the angles of a polygon object are 16 bit; the Mac release and Descent 2 convert them wrongly.
- The level checksum of network games is added up in PC byte order. It contains the side normals, so the vector
  routines must give the same bits as on the PC.

## The column "Confirmed"

- no: not changed yet, or changed but not tested
- converted: the line ran on m68k with real data and the value was the same as on x86
- yes: converted, and the code named in "Used in" ran with it in the game on m68k
- unused: converted, but nothing in the game uses the value

## Files and memory: 93 places, 75 confirmed

### 2d/font.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E001 |  659 | file id 'PSFN', int                                |                         | unused    |
| E002 |  660 | font data size, int                                | 2d/font.c:668           | yes       |
| E003 |  667 | header: 5 shorts, 4 offsets                        | 2d/font.c:570           | yes       |
| E004 |  673 | character widths, short                            | 2d/font.c:188           | yes       |

E003, fields nothing uses: ft_bytewidth

### 2d/pcx.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E005 |   91 | PCX header, shorts                                 | 2d/pcx.c:115            | yes       |
| E006 |  211 | PCX header written, shorts                         | 2d/pcx.c:115            | yes       |

E005, fields nothing uses: Hdpi, Vdpi, BytesPerLine

E006, fields nothing uses: Hdpi, Vdpi, BytesPerLine

### cfile/cfile.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E008 |  196 | length of each file in the hog, int                | cfile/cfile.c:238       | yes       |

### iff/iff.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E009 |  269 | IFF chunk id, 4 characters as a long               | iff/iff.c:643           | yes       |

### main/automap.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E047 |  888 | edge search: two shorts compared as a long         | main/automap.c:950      | yes       |

### main/bm.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E048 |  123 | NumTextures int                                    | main/collide.c:1279     | converted |
| E049 |  124 | Textures[800] bitmap_index ushort                  | main/collide.c:772      | yes       |
| E050 |  125 | TmapInfo[800]                                      | main/collide.c:660      | yes       |
| E051 |  130 | Num_vclips int                                     |                         | unused    |
| E052 |  131 | Vclip[70]                                          | main/fireball.c:166     | yes       |
| E053 |  133 | Num_effects int                                    | main/effects.c:126      | yes       |
| E054 |  134 | Effects[60]                                        | main/effects.c:161      | yes       |
| E055 |  136 | Num_wall_anims int                                 |                         | unused    |
| E056 |  137 | WallAnims[30]                                      | main/wall.c:547         | yes       |
| E057 |  139 | N_robot_types int                                  | main/gamesave.c:454     | converted |
| E058 |  140 | Robot_info[30]                                     | main/newdemo.c:1130     | yes       |
| E059 |  142 | N_robot_joints int                                 |                         | unused    |
| E060 |  143 | Robot_joints[600]: jointnum, angles p, b, h short  | main/ai.c:1067          | yes       |
| E061 |  145 | N_weapon_types int                                 | main/paging.c:419       | yes       |
| E062 |  146 | Weapon_info[30]                                    | main/laser.c:337        | yes       |
| E063 |  148 | N_powerup_types int                                | main/paging.c:414       | yes       |
| E064 |  149 | Powerup_info[29]                                   | main/paging.c:415       | yes       |
| E065 |  151 | N_polygon_models int                               | main/bm.c:312           | yes       |
| E066 |  152 | polygon models: header fields                      | main/ai.c:1071          | yes       |
| E067 |  157 | polygon model data: shorts, vectors, uvls          | main/polyobj.c:591      | yes       |
| E068 |  160 | Gauges[] bitmap_index ushort                       | main/gauges.c:862       | yes       |
| E069 |  162 | Dying_modelnums[85] int                            | main/fireball.c:930     | yes       |
| E070 |  163 | Dead_modelnums[85] int                             | main/paging.c:302       | yes       |
| E071 |  165 | ObjBitmaps[210] bitmap_index ushort                | main/effects.c:143      | yes       |
| E072 |  166 | ObjBitmapPtrs[210] ushort                          | main/paging.c:192       | yes       |
| E073 |  168 | player ship                                        | main/newdemo.c:1145     | yes       |
| E074 |  170 | Num_cockpits int                                   |                         | unused    |
| E075 |  171 | cockpit_bitmap[4] bitmap_index ushort              | main/game.c:583         | yes       |
| E076 |  176 | Num_total_object_types int                         | main/gamesave.c:516     | yes       |
| E077 |  179 | ObjStrength[100] fix                               | main/gamesave.c:519     | yes       |
| E078 |  181 | First_multi_bitmap_num int                         | main/multi.c:1930       | converted |
| E079 |  183 | N_controlcen_guns int                              | main/cntrlcen.c:389     | yes       |
| E080 |  184 | controlcen_gun_points[] vectors                    | main/cntrlcen.c:149     | yes       |
| E081 |  185 | controlcen_gun_dirs[] vectors                      | main/cntrlcen.c:151     | yes       |
| E082 |  186 | exit_modelnum int                                  | main/endlevel.c:1043    | converted |
| E083 |  187 | destroyed_exit_modelnum int                        | main/endlevel.c:1043    | converted |

E050, fields nothing uses: lighting

E054, fields nothing uses: vc.play_time, vc.flags, vc.sound_num, vc.light_value

E058, fields nothing uses: lighting, fire_power, shield, always_0xabcd

E066, fields nothing uses: mins, maxs

E073, fields nothing uses: reverse_thrust, brakes

### main/gamemine.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E096 |  307 | Num_vertices ushort                                | main/automap.c:520      | yes       |
| E097 |  311 | Num_segments ushort                                | main/ai.c:3613          | yes       |
| E098 |  315 | Vertices[] vectors                                 | main/automap.c:780      | yes       |
| E099 |  324 | segment children[bit] short                        | main/ai.c:3598          | yes       |
| E100 |  330 | segment verts[8] short                             | main/gameseg.c:236      | yes       |
| E101 |  339 | segment value short                                |                         | unused    |
| E102 |  347 | static_light ushort                                | main/lighting.c:439     | yes       |
| E103 |  374 | side tmap_num ushort                               | main/collide.c:660      | yes       |
| E104 |  382 | side tmap_num2 short                               | main/collide.c:768      | yes       |
| E105 |  387 | uvl u short                                        | main/fvi.c:1423         | yes       |
| E106 |  389 | uvl v short                                        | main/fvi.c:1424         | yes       |
| E107 |  391 | uvl l ushort                                       | main/render.c:508       | yes       |

### main/gamesave.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E108 |  558 | read_int(), all callers                            | main/ai.c:1071          | yes       |
| E109 |  568 | read_fix(), all callers                            | main/ai.c:1511          | yes       |
| E110 |  578 | read_short(), all callers                          | main/ai.c:990           | yes       |
| E111 |  588 | read_fixang(), all callers                         | main/newdemo.c:1270     | yes       |
| E112 |  854 | file info: signature, version, size                | main/gamesave.c:976     | yes       |
| E113 |  912 | N_save_pof_names, 2 bytes read into an int         | main/gamesave.c:943     | yes       |
| E114 |  950 | walls                                              | main/wall.c:487         | yes       |
| E117 | 1008 | active doors                                       | main/wall.c:480         | no        |
| E119 | 1066 | reactor triggers                                   | main/cntrlcen.c:216     | converted |
| E120 | 1088 | robot makers                                       | main/fuelcen.c:580      | converted |

E112, fields nothing uses: fileinfo_signature (only checked), fileinfo_sizeof

E114, fields nothing uses: pad

E120, fields nothing uses: hit_points, interval, segnum

### main/newdemo.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E240 |  943 | nd_write_short(), all callers                      | main/ai.c:990           | yes       |
| E241 |  948 | nd_write_int(), all callers                        | main/gameseq.c:532      | yes       |
| E242 |  959 | nd_write_fix(), all callers                        | main/ai.c:3076          | yes       |
| E243 |  964 | nd_write_fixang(), all callers                     | main/newdemo.c:1270     | yes       |
| E244 | 1018 | nd_read_short(), all callers                       | main/ai.c:990           | yes       |
| E245 | 1023 | nd_read_int(), all callers                         | main/gameseq.c:532      | yes       |
| E246 | 1036 | nd_read_fix(), all callers                         | main/ai.c:3076          | yes       |
| E247 | 1041 | nd_read_fixang(), all callers                      | main/newdemo.c:1270     | yes       |
| E248 | 1101 | signature: short read into an int                  | main/ai.c:1611          | yes       |
| E249 | 1157 | lifeleft: byte read into a fix                     | main/fireball.c:378     | yes       |
| E250 | 1985 | N_players: byte read into an int                   | main/game.c:1606        | yes       |
| E251 | 2964 | N_players: byte read into an int                   | main/game.c:1606        | yes       |
| D1   | 3676 | last_frame_length short (debug builds)             | main/newdemo.c:3692     | no        |

### main/piggy.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E252 |  618 | Pigdata_start int                                  | main/piggy.c:627        | yes       |
| E253 |  621 | GameBitmapXlat[1800] ushort                        | main/piggy.c:790        | converted |
| E254 |  630 | N_bitmaps int                                      | main/piggy.c:652        | yes       |
| E255 |  634 | N_sounds int                                       | main/piggy.c:683        | yes       |
| E256 |  648 | offset of each bitmap, int                         | main/piggy.c:678        | yes       |
| E257 |  678 | length and offset of each sound, int               | main/piggy.c:689        | yes       |
| E258 |  795 | size of an RLE bitmap, int                         | main/piggy.c:815        | yes       |

E257, fields nothing uses: data_length

### main/playsave.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E259 |  389 | pilot: header                                      | main/playsave.c:480     | yes       |
| E260 |  439 | pilot older than version 7: saved games            | main/playsave.c:547     | no        |
| E261 |  590 | pilot: header written                              | main/playsave.c:480     | yes       |

E259, fields nothing uses: id and player_struct_version (only checked)

E260, fields nothing uses: cockpit_mode, window_w, window_h, auto_leveling_on (get_saved_game() has no caller)

E261, fields nothing uses: id and player_struct_version (only checked)

### main/scores.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E270 |  354 | high scores                                        | main/scores.c:547       | yes       |
| E271 |  377 | high scores written                                | main/scores.c:547       | yes       |

E270, fields nothing uses: kill_ratio, hostage_ratio

E271, fields nothing uses: kill_ratio, hostage_ratio

### main/state.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| S1   |  357 | savegame of the other byte order refused           | main/state.c:847        | converted |

## Network and modem: 116 places, 0 confirmed

The network and modem layers are empty functions in arch/sdl, so nothing here can be confirmed yet.

### main/gameseq.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E121 |  893 | level checksum over Segments[]                     |                         | no        |

### main/modem.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E122 |  699 | serial.cfg: com_speed int                          |                         | no        |
| E123 |  702 | serial.cfg: com_port_num int                       |                         | no        |
| E124 |  716 | serial.cfg: com_custom_port int                    |                         | no        |
| E125 |  718 | serial.cfg: com_custom_irq int                     |                         | no        |
| E126 |  720 | serial.cfg: com_custom_base int                    |                         | no        |
| E127 |  753 | serial.cfg: com_speed int                          |                         | no        |
| E128 |  758 | serial.cfg: com_port_num int                       |                         | no        |
| E129 |  790 | serial.cfg: com_custom_port int                    |                         | no        |
| E130 |  798 | serial.cfg: com_custom_irq int                     |                         | no        |
| E131 |  803 | serial.cfg: com_custom_base int                    |                         | no        |
| E132 |  872 | packet checksum ushort                             |                         | no        |
| E133 | 1059 | packet checksum read as ushort                     |                         | no        |
| E134 | 2407 | checksum over the native Segments[]                |                         | no        |
| E135 | 2512 | com_sync_pack                                      |                         | no        |
| E136 | 2548 | com_sync_pack                                      |                         | no        |

### main/multi.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E140 | 1188 | Network_laser_track short                          |                         | no        |
| E141 | 1259 | shortpos                                           |                         | no        |
| E142 | 1270 | objnum short                                       |                         | no        |
| E143 | 1324 | vulcan ammo ushort                                 |                         | no        |
| E144 | 1325 | player flags uint                                  |                         | no        |
| E145 | 1348 | list of created object numbers, short (1348-1352)  |                         | no        |
| E146 | 1402 | killer short                                       |                         | no        |
| E147 | 1427 | objnum short                                       |                         | no        |
| E148 | 1488 | objnum short                                       |                         | no        |
| E149 | 1607 | segnum short                                       |                         | no        |
| E150 | 1666 | to_target vms_vector, 3 fix                        |                         | no        |
| E151 | 1668 | objnum short                                       |                         | no        |
| E152 | 1689 | segnum short                                       |                         | no        |
| E153 | 1690 | objnum short                                       |                         | no        |
| E154 | 1698 | position vms_vector, 3 fix                         |                         | no        |
| E155 | 1763 | score int (1763 and 1765)                          |                         | no        |
| E156 | 1797 | wallnum short                                      |                         | no        |
| E157 | 1798 | hps fix                                            |                         | no        |
| E158 | 1821 | game id uint                                       |                         | no        |
| E159 | 1834 | game id uint                                       |                         | no        |
| E160 | 1850 | netplayer_stats                                    |                         | no        |
| E161 | 1858 | netplayer_stats                                    |                         | no        |
| E162 | 2090 | Network_laser_track short                          |                         | no        |
| E163 | 2108 | objnum ushort                                      |                         | no        |
| E164 | 2159 | vulcan ammo ushort                                 |                         | no        |
| E165 | 2161 | player flags uint                                  |                         | no        |
| E166 | 2180 | created object numbers short                       |                         | no        |
| E167 | 2223 | objnum short                                       |                         | no        |
| E168 | 2238 | shortpos                                           |                         | no        |
| E169 | 2263 | killer objnum short                                |                         | no        |
| E170 | 2292 | objnum short                                       |                         | no        |
| E171 | 2358 | segnum short                                       |                         | no        |
| E172 | 2391 | vms_vector, 3 fix                                  |                         | no        |
| E173 | 2393 | objnum short                                       |                         | no        |
| E174 | 2410 | segnum short                                       |                         | no        |
| E175 | 2411 | objnum short                                       |                         | no        |
| E176 | 2413 | position vms_vector, 3 fix                         |                         | no        |
| E177 | 2485 | score int                                          |                         | no        |
| E178 | 2498 | game id uint                                       |                         | no        |
| E179 | 2511 | game id uint                                       |                         | no        |
| E180 | 2554 | wallnum short                                      |                         | no        |
| E181 | 2555 | hps fix                                            |                         | no        |
| E182 | 2779 | game id from the first 4 bytes of the callsigns    |                         | no        |

### main/multibot.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E183 |  345 | objnum short                                       |                         | no        |
| E184 |  369 | objnum short                                       |                         | no        |
| E185 |  421 | objnum short                                       |                         | no        |
| E186 |  423 | shortpos                                           |                         | no        |
| E187 |  471 | objnum short, also kept in robot_fire_buf          |                         | no        |
| E188 |  474 | fire direction vms_vector, 3 fix                   |                         | no        |
| E189 |  501 | killer short                                       |                         | no        |
| E190 |  503 | objnum short                                       |                         | no        |
| E191 |  520 | objnum short                                       |                         | no        |
| E192 |  537 | boss objnum short                                  |                         | no        |
| E193 |  540 | objnum short                                       |                         | no        |
| E194 |  542 | segnum short                                       |                         | no        |
| E195 |  577 | segnum short                                       |                         | no        |
| E196 |  578 | position vms_vector, 3 fix                         |                         | no        |
| E197 |  588 | created object numbers short                       |                         | no        |
| E198 |  607 | objnum short                                       |                         | no        |
| E199 |  649 | objnum short                                       |                         | no        |
| E200 |  687 | objnum short                                       |                         | no        |
| E201 |  724 | shortpos                                           |                         | no        |
| E202 |  737 | objnum short                                       |                         | no        |
| E203 |  740 | fire direction vms_vector, 3 fix                   |                         | no        |
| E204 |  834 | killer short                                       |                         | no        |
| E205 |  836 | objnum short                                       |                         | no        |
| E206 |  862 | objnum short                                       |                         | no        |
| E207 |  923 | boss objnum short                                  |                         | no        |
| E208 |  926 | objnum short                                       |                         | no        |
| E209 |  927 | segnum short                                       |                         | no        |
| E210 | 1032 | segnum short                                       |                         | no        |
| E211 | 1033 | position vms_vector, 3 fix                         |                         | no        |
| E212 | 1051 | object numbers short (1051, 1052)                  |                         | no        |

### main/network.c

| ID   | Line | Data                                               | Used in                 | Confirmed |
|------|-----:|----------------------------------------------------|-------------------------|-----------|
| E213 |  847 | object packet                                      |                         | no        |
| E214 |  875 | object packet: object number short                 |                         | no        |
| E215 |  877 | object packet: remote_objnum short                 |                         | no        |
| E216 |  878 | object packet                                      |                         | no        |
| E217 |  915 | object packet: end marker -2, short                |                         | no        |
| E218 |  916 | object packet: obj_count short                     |                         | no        |
| E219 |  959 | sequence_packet                                    |                         | no        |
| E220 |  986 | netgame_info                                       |                         | no        |
| E221 |  988 | netgame_info                                       |                         | no        |
| E222 | 1078 | sequence_packet                                    |                         | no        |
| E223 | 1094 | sequence_packet                                    |                         | no        |
| E224 | 1141 | endlevel_info                                      |                         | no        |
| E225 | 1185 | netgame_info                                       |                         | no        |
| E226 | 1187 | netgame_info                                       |                         | no        |
| E227 | 1214 | sequence_packet                                    |                         | no        |
| E228 | 1239 | netgame_info                                       |                         | no        |
| E229 | 1336 | netgame_info                                       |                         | no        |
| E230 | 1391 | endlevel_info                                      |                         | no        |
| E231 | 1463 | object packet: objnum short                        |                         | no        |
| E232 | 1465 | remote_objnum short                                |                         | no        |
| E233 | 1533 | object packet                                      |                         | no        |
| E234 | 1900 | level checksum, received and own                   |                         | no        |
| E235 | 2032 | netgame_info                                       |                         | no        |
| E236 | 2034 | netgame_info                                       |                         | no        |
| E237 | 2435 | sequence_packet                                    |                         | no        |
| E238 | 2827 | frame_info                                         |                         | no        |
| E239 | 2890 | frame_info                                         |                         | no        |

## Nothing to do

- `2d/rle.c` 397: the size in front of RLE data is only used in memory.
- `main/morph.c` 178, 220, 289 and `main/polyobj.c` 645: they read polygon model data, converted when loaded.
- `main/gamemine.c` 207-257 (first mine format), `main/gamesave.c` 958, 979, 1017 (walls and doors of old levels),
  `main/polyobj.c` 174-482 (POF files), `iff/iff.c` 274: nothing reads or writes these with the data of version 1.5,
  the only supported one.
- `arch/sdl/midi.c`, `arch/sdl/digi.c`: songs, WAV files and mixed samples are handled byte by byte or in the format
  of the device.
