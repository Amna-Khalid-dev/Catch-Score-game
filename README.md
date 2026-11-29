# Catch & Score

A falling-object game written in 8088 assembly (NASM, real-mode DOS .COM) for the Computer Organization & Assembly Language (COAL) course at FAST NUCES Lahore.

Move the bucket with the left and right arrow keys to catch coins and diamonds for 5, 10 or 15 points. Catching a bomb ends the game, and the game also ends after 2 minutes. It uses direct screen writes, a custom keyboard interrupt, and a custom timer interrupt, both chained to the originals.

- Phase I: start screen, game screen with all objects, timer, score and end screen
- Phase II: complete game with falling objects, movement, collisions and scoring
