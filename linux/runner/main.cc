#include "my_application.h"

#include <stdio.h>
#include <unistd.h>

int main(int argc, char** argv) {
  g_autoptr(MyApplication) app = my_application_new();
  const int status = g_application_run(G_APPLICATION(app), argc, argv);
  // 不走 exit()：它会拆掉显卡驱动的全局数据，而 Flutter 的画图线程可能还在用，
  // 偶尔会崩溃。数据在窗口关闭前已经存好
  fflush(nullptr);
  _exit(status);
}
