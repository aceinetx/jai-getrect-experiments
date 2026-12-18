#import "Basic";
#import "GetRect";
#import "Window_Creation";

Input :: #import "Input";
Simp  :: #import "Simp";

SplitRectsDirection :: enum {
    HORIZONTAL;
    VERTICAL;
};

SplitRectsOptions :: struct {
    direction: SplitRectsDirection = .HORIZONTAL;
    spacing: float = 0;
};

split_rects_to_slice :: (rect: Rect, rects: []Rect, opts: SplitRectsOptions) {
    if rects.count == 0 return;

    total_spacing := opts.spacing * (rects.count - 1);

    if opts.direction == {
    case .HORIZONTAL;
        width := (rect.w - total_spacing) / rects.count;
        x := rect.x;

        for *rects {
            it.* = get_rect(x, rect.y, width, rect.h);
            x += width + opts.spacing;
        }
    case .VERTICAL;
        height := (rect.h - total_spacing) / rects.count;
        y := rect.y;

        for *rects {
            it.* = get_rect(rect.x, y, rect.w, height);
            y += height + opts.spacing;
        }
    }
}

split_rects :: (rect: Rect, count: s32, opts: SplitRectsOptions) -> []Rect #expand {
    rects: [count]Rect;
    split_rects_to_slice(rect, rects, opts);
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

        spacing   :: 1;
        row_count :: 10;
        col_count :: 10;

        rows := split_rects(r, row_count, {direction = .VERTICAL, spacing = spacing});

        i := 0;

        theme : Label_Theme = {

        };

        for row: rows {
            cols := split_rects(row, col_count, {direction = .HORIZONTAL, spacing = spacing});
            for col: cols {
                label(col, tprint("%", i), *theme);

                i += 1;
            }
        }

        Simp.swap_buffers(win);
        sleep_milliseconds(10);
        reset_temporary_storage();
    }
}
