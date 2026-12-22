#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt profiel.json: welke klassen van Godot niet in de eigen sjabloon komen.

  gereedschap/godot/klassen.py          (nodig: godot, de gewone editor)

WEG noemt de takken die het spel niet nodig heeft; alles wat ervan afstamt gaat mee. Noemt het spel zo'n klasse toch (in een .gd, .tscn of
project.godot), dan stopt het hier met een fout: haal haar dan uit WEG en bouw opnieuw (bouw.sh)."""
import json, pathlib, re, subprocess, sys, tempfile

HIER = pathlib.Path(__file__).resolve().parent
SPEL = HIER.parent.parent / "spel"
WEG = """
AnimationMixer Animation AnimationLibrary AnimationNode AnimationNodeStateMachinePlayback AnimationNodeStateMachineTransition AnimatedSprite2D SpriteFrames
CPUParticles2D GPUParticles2D ParticleProcessMaterial
TileSet TileSetSource TileData TileMap TileMapLayer TileMapPattern
VisualShader VisualShaderNode
Skeleton2D Bone2D SkeletonModification2D SkeletonModificationStack2D SkeletonProfile BoneMap
Environment Sky CameraAttributes Compositor CompositorEffect WorldEnvironment
BaseMaterial3D PanoramaSkyMaterial ProceduralSkyMaterial PhysicalSkyMaterial FogMaterial
Mesh SurfaceTool MeshDataTool MultiMesh MeshLibrary MeshInstance2D MultiMeshInstance2D
Light2D LightOccluder2D OccluderPolygon2D
Parallax2D ParallaxBackground ParallaxLayer Path2D PathFollow2D Curve3D CurveXYZTexture CurveTexture
Line2D Polygon2D RemoteTransform2D Marker2D TouchScreenButton
VideoStream VideoStreamPlayer VideoStreamPlayback
ItemList TabBar TabContainer TextureProgressBar LinkButton GraphElement AspectRatioContainer ReferenceRect NinePatchRect ColorPicker VirtualJoystick
AudioStreamPlayer2D AudioListener2D AudioEffect AudioEffectInstance AudioStreamWAV AudioStreamGenerator AudioStreamGeneratorPlayback
AudioStreamMicrophone AudioStreamRandomizer AudioStreamPlaylist AudioStreamSynchronized
NoiseTexture2D GradientTexture1D GradientTexture2D CameraTexture ExternalTexture PlaceholderTextureLayered PlaceholderTexture3D
Texture3D Texture3DRD TextureLayeredRD Texture2DRD
RenderingDevice RDAttachmentFormat RDFramebufferPass RDPipelineColorBlendState RDPipelineColorBlendStateAttachment RDPipelineDepthStencilState
RDPipelineMultisampleState RDPipelineRasterizationState RDPipelineSpecializationConstant RDSamplerState RDShaderFile RDShaderSPIRV RDShaderSource
RDTextureFormat RDTextureView RDUniform RDVertexAttribute
RenderData RenderDataExtension RenderSceneBuffers RenderSceneBuffersConfiguration RenderSceneBuffersExtension RenderSceneData RenderSceneDataExtension
ScriptExtension ScriptLanguageExtension TextServerExtension MovieWriter ResourceImporter
AStar3D Expression UndoRedo MultiplayerAPI MultiplayerPeer PacketPeerExtension StreamPeerExtension
GDExtension GDExtensionManager
""".split()

VRAAG = """extends SceneTree
func _init():
	var uit := {}
	for c in ClassDB.get_class_list(): uit[c] = ClassDB.get_parent_class(c)
	print("KLASSEN" + JSON.stringify(uit))
	quit()
"""
with tempfile.TemporaryDirectory() as m:
    pathlib.Path(m, "vraag.gd").write_text(VRAAG)
    uit = subprocess.run(["godot", "--headless", "--script", m + "/vraag.gd"], cwd=m, capture_output=True, text=True).stdout
ouder = json.loads(next(r for r in uit.splitlines() if r.startswith("KLASSEN"))[7:])

def takken(c):
    while c:
        yield c
        c = ouder.get(c, "")

for c in WEG:
    if c not in ouder: print("onbekend (mag weg uit WEG):", c)
weg = sorted(c for c in ouder if any(t in WEG for t in takken(c)))
gebruikt = {}
for f in [*SPEL.rglob("*.gd"), *SPEL.rglob("*.tscn"), *SPEL.rglob("*.tres"), SPEL / "project.godot"]:
    if "tests" in f.relative_to(SPEL).parts or ".godot" in f.parts: continue
    tekst = f.read_text()
    if f.suffix == ".gd": tekst = re.sub(r"#.*", "", tekst)
    for w in re.findall(r"\b[A-Z]\w+\b", tekst): gebruikt.setdefault(w, f.relative_to(SPEL))
fout = [f"{c} ({gebruikt[c]})" for c in weg if c in gebruikt]
if fout: sys.exit("KLASSEN FOUT, het spel gebruikt: " + ", ".join(fout))
(HIER / "profiel.json").write_text(json.dumps({"type": "build_profile", "disabled_classes": weg}, indent=1) + "\n")
print(f"KLASSEN GOED: {len(weg)} van {len(ouder)} klassen niet in de sjabloon")
