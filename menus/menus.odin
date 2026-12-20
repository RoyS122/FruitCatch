package menus

import rl"vendor:raylib"
import "core:fmt"
import e"../engine"
import l"../levels"



MainMenuUpdate :: proc (gs: ^e.GlobalGameState) {


}


MainMenuDraw :: proc (gs: ^e.GlobalGameState) {
	rl.ClearBackground(rl.BLACK)
	rl.DrawText("FruitCatcher", gs.window_size.x / 2 - rl.MeasureText("FruitCatcher", 40) / 2, 30, 40, rl.WHITE)



	if rl.GuiButton({f32(gs.window_size.x / 2 - 200 / 2), 120, 200, 40}, "Play") {
		gs.currentlevel = l.InitLevel0(gs);
		gs.state = .Running;
    }

    if rl.GuiButton({f32(gs.window_size.x / 2 - 200 / 2), 240, 200, 40}, "Quit") {
    	gs.exitwd = true;
     	fmt.println(gs.dt)
    }
}

GameOverMenuDraw :: proc (gs: ^e.GlobalGameState) {
	rl.ClearBackground(rl.BLACK)
	rl.DrawText("Game Over", gs.window_size.x / 2 - rl.MeasureText("Game Over", 40) / 2, 30, 40, rl.WHITE)

	score: cstring = fmt.ctprintf("Score : %d", gs.currentlevel.score);
	rl.DrawText(score, gs.window_size.x / 2 - rl.MeasureText(score, 30) / 2, 100, 30, rl.WHITE)


	if rl.GuiButton({f32(gs.window_size.x / 2 - 200 / 2), 240, 200, 40}, "Retry") {
		gs.currentlevel = l.InitLevel0(gs);
		gs.state = .Running;
		e.StartRound(&gs.currentlevel);

    }


}
