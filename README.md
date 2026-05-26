# 鼠标侧键导航

鼠标侧键导航是一个 macOS 菜单栏小工具，用来把鼠标侧键映射成前进和后退快捷键。

## 行为

- 侧键 4 发送 `Command-[`，用于后退。
- 侧键 5 发送 `Command-]`，用于前进。
- 其他鼠标事件保持原样。

## 构建

```bash
swift build
```

## 测试

```bash
swift test
```

测试使用 Swift Testing，因为当前本机 Command Line Tools 没有包含 XCTest 模块。

## 打包 App

```bash
./scripts/build-app.sh
```

App 会生成在：

```text
.build/release/MouseSideNav.app
```

## 权限

这个 App 需要辅助功能权限。如果侧键导航没有生效，请打开：

```text
系统设置 > 隐私与安全性 > 辅助功能
```

然后启用鼠标侧键导航，或者启用用来运行它的终端。

## 手动验证

1. 运行 `./scripts/build-app.sh`。
2. 打开 `.build/release/MouseSideNav.app`。
3. 按提示授予辅助功能权限。
4. 打开 Finder 并进入几个文件夹。
5. 按侧键 4 确认可以后退。
6. 按侧键 5 确认可以前进。
7. 在菜单栏里停用映射，确认侧键不再触发导航。
8. 从菜单栏退出 App。
