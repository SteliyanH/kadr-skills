# kadr-skills

Teaches AI coding agents to write video code with
[kadr](https://github.com/SteliyanH/kadr), the declarative Swift video library.

An agent can't watch the video it makes, and code that compiles can still
export at the wrong shape, cropped or silent. Ask an agent with this skill for
"a vertical recap of these three clips with music and a title", and it:

- writes kadr instead of raw AVFoundation, and asks before adding the package;
- picks the output shape first (kadr exports vertical unless told otherwise);
- avoids the mistakes that compile but come out wrong: clip-relative keyframe
  times, transitions at the ends, overlays that can't export on the iOS
  Simulator;
- **checks its own work**: it exports, reads the file's size and length back,
  saves frames as PNGs and looks at them.

## Install

**Claude Code**

```
/plugin marketplace add SteliyanH/kadr-skills
/plugin install kadr@kadr
```

**Other agents that read Agent Skills** (a `SKILL.md` folder): copy
`skills/kadr` into the folder your agent loads skills from. For Claude Code
without the plugin, that is `.claude/skills/` in a project or `~/.claude/skills/`:

```sh
git clone --depth 1 https://github.com/SteliyanH/kadr-skills.git /tmp/kadr-skills
cp -R /tmp/kadr-skills/skills/kadr .claude/skills/
```

**Cursor**: add the rule to your project.

```sh
mkdir -p .cursor/rules
curl -fsSL https://raw.githubusercontent.com/SteliyanH/kadr-skills/main/cursor/kadr.mdc -o .cursor/rules/kadr.mdc
```

**Anything else**: point it at kadr's
[`llms.txt`](https://steliyanh.github.io/kadr/llms.txt), or
[`llms-full.txt`](https://steliyanh.github.io/kadr/llms-full.txt) for every
article in one file.

## What's in it

- [`skills/kadr/SKILL.md`](skills/kadr/SKILL.md): how a video is put together,
  the presets, the rules that are easy to get wrong, and the export check.
- [`skills/kadr/references/`](skills/kadr/references): kadr's articles
  (Getting Started, a Cookbook of seventeen recipes, keyframes, layers,
  slideshows, compositors, frame accuracy, Simulator issues), which the agent
  reads when a task needs one, and
  [Checking an export](skills/kadr/references/checking-an-export.md), the
  check as a ready-made test.
- [`cursor/kadr.mdc`](cursor/kadr.mdc): the same guidance as a Cursor rule.

## How it stays correct

Wrong advice in a skill is worse than none, so CI checks it on every change:

- The articles in `references/` are copied unchanged from a kadr release
  (`Tools/sync-docs.sh`), whose own CI compiles every snippet in them.
- Every Swift block the skill adds is compiled against that release
  (`Tools/snippets.py` and the `Checks` package).
- The export check runs on macOS: it exports a video with a dissolve and a text
  overlay, checks the size and the duration, and saves the frames.
- The Cursor rule is regenerated from `SKILL.md` and compared.

The skill's version is the kadr version it was checked against.

## Contributing

Issues and pull requests are welcome, especially a prompt where an agent with
this skill still got kadr wrong. Contributions are accepted under kadr's
[Contributor License Agreement](https://github.com/SteliyanH/kadr/blob/main/CLA.md),
which you sign once, on your first pull request, for every kadr repository.

## License

Apache 2.0. See [LICENSE](LICENSE).
