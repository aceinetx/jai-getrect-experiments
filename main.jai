#import "Basic";
#import "GetRect";
#import "Window_Creation";

Input :: #import "Input";
Simp  :: #import "Simp";

SplitRectsDirection :: enum {
    HORIZONTAL;
    VERTICAL;
};

split_rects_to_slice :: (rect: Rect, rects: []Rect, direction: SplitRectsDirection) {
    if direction == {
    case .HORIZONTAL;
        width := rect.w / rects.count;
        x := rect.x;

        for *rects {
            it.* = get_rect(x, rect.y, width, rect.h);
            x += width;
        }
    case .VERTICAL;
        height := rect.h / rects.count;
        y := rect.y;

        for *rects {
            it.* = get_rect(rect.x, y, rect.w, height);
            y += height;
        }
    }
}

split_rects :: (rect: Rect, count: s32, direction: SplitRectsDirection) -> []Rect #expand {
    rects: [count]Rect;
    split_rects_to_slice(rect, rects, direction);
    return rects;
}

main :: () {
    win := create_window(800, 600, "doin summin");
    Simp.set_render_target(win);

    ui_init();

    quit := false;
    while !quit {
        Input.update_window_events();

        for Input.get_window_resizes() {
            Simp.update_window(it.window);
        }

        for event : Input.events_this_frame {
            if event.type == .QUIT then quit = true;

            getrect_handle_event(event);
        }

        Simp.clear_render_target(0.15, 0.15, 0.18, 1.0);

        width, height := Simp.get_render_dimensions(win);
        current_time  := seconds_since_init();
        ui_per_frame_update(win, width, height, current_time);

        r := get_rect(0, 0, xx width, xx height);

        rows := split_rects(r, 4, .VERTICAL);

        i := 0;
        for row: rows {
            cols := split_rects(row, 4, .HORIZONTAL);
            for col: cols {
                if button(col, tprint("%", i), identifier = i) {
                }

                i += 1;
            }
        }

        Simp.swap_buffers(win);
        sleep_milliseconds(10);
        reset_temporary_storage();
    }
}
