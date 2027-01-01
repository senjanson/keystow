#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  FlMethodChannel* files_channel;
  FlMethodChannel* clipboard_channel;

  // 盯着剪贴板时是信号的编号，没盯时是 0
  gulong clipboard_watch;
  // 剪贴板每变一次加一
  guint clipboard_change;
  // 上次看到的文字的哈希值。只有 Wayland 要用，见 clipboard_text_cb
  guint clipboard_seen;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// 用随应用打包的图标。没有安装 .desktop 文件时，任务栏靠它显示图标（只对 X11 有效）
static void set_window_icon(GtkWindow* window) {
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  if (exe == nullptr) return;
  g_autofree gchar* dir = g_path_get_dirname(exe);
  g_autofree gchar* path =
      g_build_filename(dir, "data", "flutter_assets", "assets", "icon",
                       "app_icon.png", nullptr);
  g_autoptr(GdkPixbuf) icon =
      gdk_pixbuf_new_from_file_at_size(path, 256, 256, nullptr);
  if (icon != nullptr) gtk_window_set_icon(window, icon);
}

static void file_response_cb(GtkNativeDialog* dialog, gint response,
                             gpointer user_data) {
  g_autoptr(FlMethodCall) call = FL_METHOD_CALL(user_data);
  g_autofree gchar* path =
      response == GTK_RESPONSE_ACCEPT
          ? gtk_file_chooser_get_filename(GTK_FILE_CHOOSER(dialog))
          : nullptr;
  g_autoptr(FlValue) result =
      path != nullptr ? fl_value_new_string(path) : fl_value_new_null();
  fl_method_call_respond_success(call, result, nullptr);
  g_object_unref(dialog);
}

static const gchar* string_argument(FlMethodCall* call, const gchar* name) {
  FlValue* value = fl_value_lookup_string(fl_method_call_get_args(call), name);
  return value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_STRING
             ? fl_value_get_string(value)
             : nullptr;
}

// 只让选这几种文件，[name] 是窗口里显示的说明。[patterns] 是空的就不限制
static void add_file_filter(GtkFileChooser* chooser, const gchar* name,
                            FlValue* patterns) {
  if (patterns == nullptr || fl_value_get_type(patterns) != FL_VALUE_TYPE_LIST ||
      fl_value_get_length(patterns) == 0) {
    return;
  }
  GtkFileFilter* filter = gtk_file_filter_new();
  gtk_file_filter_set_name(filter, name);
  for (size_t i = 0; i < fl_value_get_length(patterns); i++) {
    gtk_file_filter_add_pattern(
        filter, fl_value_get_string(fl_value_get_list_value(patterns, i)));
  }
  gtk_file_chooser_add_filter(chooser, filter);
}

// 系统的保存、打开、选文件夹窗口。不用 file_picker：它要另外装 zenity 之类的程序
static void files_method_cb(FlMethodChannel* channel, FlMethodCall* call,
                            gpointer user_data) {
  const gchar* method = fl_method_call_get_name(call);
  GtkFileChooserAction action;
  if (g_strcmp0(method, "save") == 0) {
    action = GTK_FILE_CHOOSER_ACTION_SAVE;
  } else if (g_strcmp0(method, "open") == 0) {
    action = GTK_FILE_CHOOSER_ACTION_OPEN;
  } else if (g_strcmp0(method, "folder") == 0) {
    action = GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER;
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  GtkFileChooserNative* dialog = gtk_file_chooser_native_new(
      string_argument(call, "title"), GTK_WINDOW(user_data), action, nullptr,
      nullptr);
  GtkFileChooser* chooser = GTK_FILE_CHOOSER(dialog);
  const gchar* directory = string_argument(call, "directory");
  if (directory != nullptr) {
    gtk_file_chooser_set_current_folder(chooser, directory);
  }
  if (action == GTK_FILE_CHOOSER_ACTION_SAVE) {
    gtk_file_chooser_set_do_overwrite_confirmation(chooser, TRUE);
    gtk_file_chooser_set_current_name(chooser, string_argument(call, "name"));
  }
  add_file_filter(
      chooser, string_argument(call, "filter"),
      fl_value_lookup_string(fl_method_call_get_args(call), "patterns"));
  gtk_native_dialog_set_modal(GTK_NATIVE_DIALOG(dialog), TRUE);
  g_signal_connect(dialog, "response", G_CALLBACK(file_response_cb),
                   g_object_ref(call));
  gtk_native_dialog_show(GTK_NATIVE_DIALOG(dialog));
}

// 别的程序来粘贴时才给内容。[info] 是 1 时要的是密码标记
static void clipboard_get_cb(GtkClipboard* clipboard, GtkSelectionData* data,
                             guint info, gpointer user_data) {
  if (info == 1) {
    gtk_selection_data_set(data, gtk_selection_data_get_target(data), 8,
                           reinterpret_cast<const guchar*>("secret"), 6);
  } else {
    gtk_selection_data_set_text(data, static_cast<const gchar*>(user_data), -1);
  }
}

static void clipboard_clear_cb(GtkClipboard* clipboard, gpointer user_data) {
  g_free(user_data);
}

// 写入密码，带上剪贴板工具（KDE 的 Klipper 等）认的标记，不进它们的历史
static gboolean set_sensitive_text(const gchar* text) {
  GtkTargetList* list = gtk_target_list_new(nullptr, 0);
  gtk_target_list_add_text_targets(list, 0);
  gtk_target_list_add(
      list, gdk_atom_intern_static_string("x-kde-passwordManagerHint"), 0, 1);
  gint count = 0;
  GtkTargetEntry* targets = gtk_target_table_new_from_list(list, &count);
  gchar* copy = g_strdup(text);
  gboolean ok = gtk_clipboard_set_with_data(
      gtk_clipboard_get(GDK_SELECTION_CLIPBOARD), targets, count,
      clipboard_get_cb, clipboard_clear_cb, copy);
  if (!ok) g_free(copy);
  gtk_target_table_free(targets, count);
  gtk_target_list_unref(list);
  return ok;
}

// 看一次剪贴板：先看有没有密码标记，再取文字。两步都是异步的
struct ClipboardPeek {
  MyApplication* app;
  guint change;
  // 为假时只记下来，不告诉 Dart
  gboolean announce;
  gboolean concealed;
};

static void clipboard_peek_free(ClipboardPeek* peek) {
  g_object_unref(peek->app);
  g_free(peek);
}

// 期间剪贴板又变了，或者已经不盯了
static gboolean clipboard_peek_stale(ClipboardPeek* peek) {
  MyApplication* self = peek->app;
  return self->clipboard_watch == 0 || self->clipboard_channel == nullptr ||
         self->clipboard_change != peek->change;
}

static void clipboard_text_cb(GtkClipboard* clipboard, const gchar* text,
                              gpointer user_data) {
  ClipboardPeek* peek = static_cast<ClipboardPeek*>(user_data);
  MyApplication* self = peek->app;
  if (text != nullptr && text[0] != '\0' && !clipboard_peek_stale(peek)) {
    // Wayland 上每次切回本窗口都会通知一次，剪贴板没变也一样，不能反复发
    gboolean repeats = TRUE;
#ifdef GDK_WINDOWING_X11
    repeats = !GDK_IS_X11_DISPLAY(gdk_display_get_default());
#endif
    const guint hash = g_str_hash(text);
    const gboolean seen = repeats && hash == self->clipboard_seen;
    self->clipboard_seen = hash;
    if (peek->announce && !seen) {
      g_autoptr(FlValue) args = fl_value_new_map();
      fl_value_set_string_take(args, "text", fl_value_new_string(text));
      fl_value_set_string_take(args, "concealed",
                               fl_value_new_bool(peek->concealed));
      fl_method_channel_invoke_method(self->clipboard_channel, "copied", args,
                                      nullptr, nullptr, nullptr);
    }
  }
  clipboard_peek_free(peek);
}

static void clipboard_targets_cb(GtkClipboard* clipboard, GdkAtom* targets,
                                 gint count, gpointer user_data) {
  ClipboardPeek* peek = static_cast<ClipboardPeek*>(user_data);
  // 问不出有哪些格式，就不知道是不是密码，不要
  if (targets == nullptr || count <= 0 || clipboard_peek_stale(peek)) {
    clipboard_peek_free(peek);
    return;
  }
  const GdkAtom hint =
      gdk_atom_intern_static_string("x-kde-passwordManagerHint");
  for (gint i = 0; i < count; i++) {
    if (targets[i] == hint) peek->concealed = TRUE;
  }
  gtk_clipboard_request_text(clipboard, clipboard_text_cb, peek);
}

static void clipboard_peek(MyApplication* self, GtkClipboard* clipboard,
                           gboolean announce) {
  ClipboardPeek* peek = g_new0(ClipboardPeek, 1);
  peek->app = MY_APPLICATION(g_object_ref(self));
  peek->change = self->clipboard_change;
  peek->announce = announce;
  gtk_clipboard_request_targets(clipboard, clipboard_targets_cb, peek);
}

// 剪贴板换了主人。Wayland 只告诉正在用的窗口，在别处复制的，切回来才收到
static void clipboard_owner_change_cb(GtkClipboard* clipboard,
                                      GdkEventOwnerChange* event,
                                      gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  self->clipboard_change++;
  // 主人是本程序的窗口，就是自己写的（包括在输入框里复制的）。别的程序的窗口是
  // 空的或者 FOREIGN
  GdkWindow* owner = gdk_selection_owner_get(GDK_SELECTION_CLIPBOARD);
  if (owner != nullptr &&
      gdk_window_get_window_type(owner) != GDK_WINDOW_FOREIGN) {
    self->clipboard_seen = 0;
    return;
  }
  if (event->reason == GDK_OWNER_CHANGE_NEW_OWNER) {
    clipboard_peek(self, clipboard, TRUE);
  }
}

static void clipboard_start(MyApplication* self) {
  if (self->clipboard_watch != 0) return;
  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  self->clipboard_watch =
      g_signal_connect(clipboard, "owner-change",
                       G_CALLBACK(clipboard_owner_change_cb), self);
  // 打开之前复制的不算。Wayland 上切回来会再通知一次，要先记下
  clipboard_peek(self, clipboard, FALSE);
}

static void clipboard_stop(MyApplication* self) {
  if (self->clipboard_watch == 0) return;
  g_signal_handler_disconnect(gtk_clipboard_get(GDK_SELECTION_CLIPBOARD),
                              self->clipboard_watch);
  self->clipboard_watch = 0;
  self->clipboard_change++;
}

// 写密码；开着剪贴板同步时，别的程序复制了文字就告诉 Dart，
// 见 lib/core/platform/clipboard_bridge_provider.dart
static void clipboard_method_cb(FlMethodChannel* channel, FlMethodCall* call,
                                gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  const gchar* method = fl_method_call_get_name(call);
  g_autoptr(FlValue) result = nullptr;
  if (g_strcmp0(method, "setSensitiveText") == 0) {
    const gchar* text = string_argument(call, "text");
    result = fl_value_new_bool(text != nullptr && set_sensitive_text(text));
  } else if (g_strcmp0(method, "start") == 0) {
    clipboard_start(self);
    // 系统不会拦着不让读
    result = fl_value_new_bool(FALSE);
  } else if (g_strcmp0(method, "stop") == 0) {
    clipboard_stop(self);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  fl_method_call_respond_success(call, result, nullptr);
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);

  // 再次启动时，系统转给已经在运行的这一个：切到前面就行，不再开窗口
  GList* windows = gtk_application_get_windows(GTK_APPLICATION(application));
  if (windows != nullptr) {
    GtkWidget* existing = GTK_WIDGET(windows->data);
    // 还没画出第一帧的先不管，画好了自己会显示
    if (gtk_widget_get_visible(existing)) {
      gtk_window_present(GTK_WINDOW(existing));
    }
    return;
  }

  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Keystow");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Keystow");
  }

  // 尺寸和 Mac 版一致
  gtk_window_set_default_size(window, 1080, 740);
  set_window_icon(window);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  // 限制内容区而不是窗口：GNOME、Wayland 上窗口还包括标题栏和阴影
  gtk_widget_set_size_request(GTK_WIDGET(view), 800, 600);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->files_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "com.sen.password_vault/files", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->files_channel, files_method_cb, window, nullptr);
  self->clipboard_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "com.sen.password_vault/clipboard", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->clipboard_channel, clipboard_method_cb, self, nullptr);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    // 会话总线有问题，查不了有没有别的实例。照常启动，不能因此打不开
    g_warning("Failed to register as unique: %s", error->message);
    g_clear_error(&error);
    g_application_set_flags(application, G_APPLICATION_NON_UNIQUE);
  }
  if (!g_application_get_is_registered(application) &&
      !g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  clipboard_stop(self);
  g_clear_object(&self->files_channel);
  g_clear_object(&self->clipboard_channel);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  MyApplication* self = MY_APPLICATION(g_object_new(
      my_application_get_type(), "application-id", APPLICATION_ID, nullptr));

  // 同一个密码库只能由一个实例打开：设置文件在每个实例里各有一份缓存，后写的会盖掉
  // 先写的。GApplication 默认就只开一个，这里只放开调试版，和界面测试里的“另一台
  // 电脑”（tool/ui_test/peer.dart，同一个程序，密码库在内存里）
#ifdef NDEBUG
  const gboolean allow_many = g_getenv("KEYSTOW_UI_PEER") != nullptr;
#else
  const gboolean allow_many = TRUE;
#endif
  if (allow_many) {
    g_application_set_flags(G_APPLICATION(self), G_APPLICATION_NON_UNIQUE);
  }
  return self;
}
