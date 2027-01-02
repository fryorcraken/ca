// Shows a counter moved with Up and Down, the last message from the phone, and
// whether the phone is connected. Each change is also logged.
#include <pebble.h>

static Window *s_window;
static TextLayer *s_layer;
static int s_count;
static char s_message[32] = "no message";
static char s_screen[96];

static void show(void) {
  const char *link = connection_service_peek_pebble_app_connection() ? "connected" : "disconnected";
  snprintf(s_screen, sizeof(s_screen), "count %d\n%s\n%s", s_count, s_message, link);
  text_layer_set_text(s_layer, s_screen);
  APP_LOG(APP_LOG_LEVEL_INFO, "screen: count %d | %s | %s", s_count, s_message, link);
}

static void up(ClickRecognizerRef r, void *ctx) { s_count++; show(); }
static void down(ClickRecognizerRef r, void *ctx) { s_count--; show(); }
static void reset(ClickRecognizerRef r, void *ctx) { s_count = 0; show(); }

static void clicks(void *ctx) {
  window_single_click_subscribe(BUTTON_ID_UP, up);
  window_single_click_subscribe(BUTTON_ID_DOWN, down);
  window_long_click_subscribe(BUTTON_ID_SELECT, 700, reset, NULL);
}

static void received(DictionaryIterator *it, void *ctx) {
  Tuple *t = dict_find(it, MESSAGE_KEY_Text);
  if (t) snprintf(s_message, sizeof(s_message), "%s", t->value->cstring);
  show();
}

static void connection(bool connected) { show(); }

static void load(Window *window) {
  Layer *root = window_get_root_layer(window);
  GRect b = layer_get_bounds(root);
  s_layer = text_layer_create(GRect(0, b.size.h / 2 - 50, b.size.w, 100));
  text_layer_set_font(s_layer, fonts_get_system_font(FONT_KEY_GOTHIC_28_BOLD));
  text_layer_set_text_alignment(s_layer, GTextAlignmentCenter);
  layer_add_child(root, text_layer_get_layer(s_layer));
  show();
}

static void unload(Window *window) { text_layer_destroy(s_layer); }

int main(void) {
  s_window = window_create();
  window_set_click_config_provider(s_window, clicks);
  window_set_window_handlers(s_window, (WindowHandlers){.load = load, .unload = unload});
  app_message_register_inbox_received(received);
  app_message_open(256, 64);
  connection_service_subscribe((ConnectionHandlers){.pebble_app_connection_handler = connection});
  window_stack_push(s_window, true);
  app_event_loop();
  window_destroy(s_window);
}
