<h1 align="center">OpenSprogskole</h1>
<h3 align="center">Your language school life</h3>

<p align="center"><img alt="Github build status" src="https://github.com/000exploit/opensprogskole-assisted/actions/workflows/ci.yml/badge.svg"> <img alt="GitHub repo size" src="https://img.shields.io/github/repo-size/000exploit/opensprogskole-assisted"> <img alt="GitHub License" src="https://img.shields.io/github/license/000exploit/opensprogskole-assisted"> <img alt="GitHub Tag" src="https://img.shields.io/github/v/tag/000exploit/opensprogskole-assisted"></p>

<p align="center"><i>Learning Danish at language school? This app is for you.</i></p>

---

![](data/screenshots/greetings.png)

OpenSprogskole is an application for Danish language schools, written in Vala and using GTK4 and libadwaita for its modern UI. It allows you to view your schedule, grades, homework and report when you are sick or unavailable.

Currently, the application supports the following language schools:

- [Sprogcenter Midt](https://sprogcentermidt.dk)
- Experimental support for [LUDUS](https://egsoftware.com/dk/uddannelse/eg-ludus-suite) API

# Install

## From source

<details>
<summary>Dependencies</summary>

- `gio-2.0` >= 2.84
- `glib-2.0` >= 2.84
- `gtk-4` >= 4.22
- `json-glib-1.0` >= 1.10
- `libadwaita-1` >= 1.7
- `libm` ? 
- `libsecret-1` ?
- `libsoup-3` >= 3.6
- `valac` ?

</details>

### GNOME Builder

- Clone
- Open in GNOME Builder
- Build

### Meson

```
meson setup build --prefix=$(PREFIX)
meson compile -C build
meson install -C build  #optional
```

# Use of Generative AI and LLMs

This project was developed with extensive assistance from Claude Code and Claude Opus 4.8. The code was reviewed and tested by me, 000exploit. However, this experience revealed that AI-generated code can appear functional while hiding subtle bugs, inconsistencies, and design flaws.

I plan to rewrite the project from scratch in a separate repository. A link will be added once the new implementation reaches feature parity with this one.

Starting from version 1.0, the use of AI-generated code in this repository is strictly prohibited. Please avoid using AI tools when reporting issues or submitting pull requests to this project.
