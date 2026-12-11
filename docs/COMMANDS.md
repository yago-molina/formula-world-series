# FWS commands

Use `/fws <command>` in chat or enter the command without prefix in the in-game Race Control command box. A player argument is a Roblox username, unambiguous prefix, or numeric UserId; `me` refers to yourself where accepted.

## Players
| Command | Function |
|---|---|
| /fws spawn [team 1–11] | Spawn your car; 22 grid slots, max 2 per team |
| /fws delete | Delete your car / return to paddock |
| /fws reset | Reset in practice or qualifying |
| /fws autogear on/off | Auto or manual gearbox |
| /fws assist on/off | Steering assist |
| /fws role | Check permission level |
| /fws help | Show basic commands |

## Race Director, Admin, Owner
| Command | Function |
|---|---|
| /fws session practice | Start practice / reset times |
| /fws session qualify | Start qualifying / reset times |
| /fws session race 10 | Prepare 10-lap race; order by previous best lap |
| /fws start | Start five lights, then release cars |
| /fws flag green/yellow/red/sc/vsc | Flag and speed control |
| /fws end | End session |
| /fws track harbor/summit/speedway | Switch test circuit; remove cars and reset session |
| /fws grid Player 4 | Assign grid slot before start |
| /fws spawnfor Player 2 | Spawn car for another player |
| /fws delete Player | Remove another driver |
| /fws engineer EngineerName PilotName | Assign engineer access to one driver's private live telemetry |
| /fws engineer EngineerName off | Remove assignment |

## Stewards (also available to Director/Admin/Owner)
| Command | Function |
|---|---|
| /fws penalty Player 5 | Add 5 s |
| /fws penalty Player 10 | Add 10 s |
| /fws dq Player | Disqualify |
| /fws invalidate Player | Invalidate current lap |
| /fws clearpenalty Player | Clear penalties and DSQ |

## Owner and Admin
| Command | Function |
|---|---|
| /fws fly | Toggle flying on your avatar, WASD + Space / Left Ctrl |
| /fws tp Player | Teleport to player |
| /fws bring Player | Bring player to you |
| /fws freeze Player | Freeze avatar and remove active car |
| /fws unfreeze Player | Unfreeze avatar |
| /fws respawn Player | Respawn |
| /fws kick Player | Remove from current server |

## Owner only
`/fws btools`: toggle temporary building tools. Choose ADD, MOVE or DELETE in toolbar. Click ground to spawn; MOVE selects an existing admin block then a destination; DELETE removes an admin block. Only blocks in FWSBuild may be modified, server limits distance and quantity. Not a Studio map editor; changes are session-local and cannot delete track assets.
