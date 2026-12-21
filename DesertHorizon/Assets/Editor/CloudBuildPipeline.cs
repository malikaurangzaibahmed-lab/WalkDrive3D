#if UNITY_EDITOR
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace DesertHorizon.EditorTools
{
    public static class CloudBuildPipeline
    {
        public const string ScenePath = "Assets/Scenes/DesertHorizon_Main.unity";

        [MenuItem("Desert Horizon/Generate Showcase Scene")]
        public static void GenerateShowcaseScene()
        {
            Directory.CreateDirectory("Assets/Scenes");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            RenderSettings.ambientLight = new Color(0.72f, 0.64f, 0.52f);
            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.82f, 0.68f, 0.49f);
            RenderSettings.fogMode = FogMode.ExponentialSquared;
            RenderSettings.fogDensity = 0.0018f;

            Material sand = Mat("Sand", new Color(0.72f, 0.48f, 0.24f));
            Material road = Mat("Road", new Color(0.105f, 0.105f, 0.10f));
            Material line = Mat("Road Markings", new Color(0.94f, 0.82f, 0.55f));
            Material body = Mat("Vehicle Paint", new Color(0.72f, 0.16f, 0.075f), 0.55f, 0.28f);
            Material glass = Mat("Glass", new Color(0.12f, 0.22f, 0.26f), 0.75f, 0.12f);
            Material rubber = Mat("Rubber", new Color(0.025f, 0.026f, 0.028f));
            Material rock = Mat("Rock", new Color(0.39f, 0.28f, 0.20f));
            Material cactus = Mat("Cactus", new Color(0.20f, 0.34f, 0.18f));
            Material gold = Mat("Sunlit Sand", new Color(0.83f, 0.61f, 0.34f));

            var terrain = GameObject.CreatePrimitive(PrimitiveType.Plane);
            terrain.name = "Desert Basin";
            terrain.transform.position = new Vector3(0, -0.2f, 100f);
            terrain.transform.localScale = new Vector3(70f, 1f, 90f);
            terrain.GetComponent<Renderer>().sharedMaterial = sand;

            // Distant layered mesas create a strong horizon silhouette.
            for (int i = 0; i < 18; i++)
            {
                float x = (i - 9) * 48f;
                float h = 18f + Mathf.PerlinNoise(i * 0.31f, 0.7f) * 34f;
                var mesa = GameObject.CreatePrimitive(PrimitiveType.Cube);
                mesa.name = "Distant Mesa";
                mesa.transform.position = new Vector3(x, h * 0.42f - 1f, 290f + (i % 3) * 22f);
                mesa.transform.localScale = new Vector3(38f + (i % 4) * 8f, h, 25f + (i % 5) * 9f);
                mesa.transform.rotation = Quaternion.Euler(0f, (i % 2 == 0 ? 1 : -1) * 7f, 0f);
                mesa.GetComponent<Renderer>().sharedMaterial = i % 2 == 0 ? rock : gold;
            }

            // Long desert highway with a subtle centre stripe and edge reflectors.
            var highway = GameObject.CreatePrimitive(PrimitiveType.Cube);
            highway.name = "Desert Highway";
            highway.transform.position = new Vector3(0f, 0.08f, 105f);
            highway.transform.localScale = new Vector3(12f, 0.18f, 310f);
            highway.GetComponent<Renderer>().sharedMaterial = road;
            for (int z = -45; z < 260; z += 12)
            {
                Cube("Centre dash", new Vector3(0f, 0.19f, z), new Vector3(0.18f, 0.025f, 5.2f), line);
                Cube("Road edge marker L", new Vector3(-5.7f, 0.22f, z), new Vector3(0.12f, 0.08f, 0.45f), gold);
                Cube("Road edge marker R", new Vector3(5.7f, 0.22f, z), new Vector3(0.12f, 0.08f, 0.45f), gold);
            }

            // Procedural roadside rocks and hardy desert plants.
            var rng = new System.Random(8128);
            for (int i = 0; i < 170; i++)
            {
                float side = rng.Next(0, 2) == 0 ? -1f : 1f;
                float x = side * (9f + (float)rng.NextDouble() * 90f);
                float z = -35f + (float)rng.NextDouble() * 310f;
                if (rng.NextDouble() < 0.56)
                {
                    var b = GameObject.CreatePrimitive(PrimitiveType.Sphere);
                    b.name = "Desert boulder";
                    b.transform.position = new Vector3(x, 0.3f, z);
                    b.transform.localScale = new Vector3(1.2f + (float)rng.NextDouble() * 4f, 0.7f + (float)rng.NextDouble() * 2.4f, 1.1f + (float)rng.NextDouble() * 3f);
                    b.transform.rotation = Quaternion.Euler(0f, (float)rng.NextDouble() * 360f, (float)rng.NextDouble() * 16f);
                    b.GetComponent<Renderer>().sharedMaterial = rock;
                }
                else
                {
                    var stem = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                    stem.name = "Desert cactus";
                    stem.transform.position = new Vector3(x, 1.15f, z);
                    stem.transform.localScale = new Vector3(0.38f, 1.15f, 0.38f);
                    stem.GetComponent<Renderer>().sharedMaterial = cactus;
                    Cube("Cactus arm", new Vector3(x + 0.48f, 1.2f, z), new Vector3(0.28f, 0.75f, 0.28f), cactus);
                }
            }

            var car = new GameObject("Player - Horizon Runner");
            car.transform.position = new Vector3(0f, 1.2f, -18f);
            CubeChild(car.transform, "Chassis", new Vector3(0f, 0f, 0f), new Vector3(2.0f, 0.58f, 4.1f), body);
            CubeChild(car.transform, "Cabin", new Vector3(0f, 0.62f, -0.15f), new Vector3(1.55f, 0.72f, 1.85f), glass);
            CubeChild(car.transform, "Front bumper", new Vector3(0f, -0.08f, 2.08f), new Vector3(2.05f, 0.2f, 0.18f), rubber);
            for (int side = -1; side <= 1; side += 2)
            for (int axle = -1; axle <= 1; axle += 2)
            {
                var wheel = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                wheel.name = "All-terrain tyre";
                wheel.transform.SetParent(car.transform, false);
                wheel.transform.localPosition = new Vector3(side * 1.03f, -0.22f, axle * 1.34f);
                wheel.transform.localRotation = Quaternion.Euler(0f, 0f, 90f);
                wheel.transform.localScale = new Vector3(0.78f, 0.22f, 0.78f);
                wheel.GetComponent<Renderer>().sharedMaterial = rubber;
            }
            var rb = car.AddComponent<Rigidbody>();
            rb.mass = 1250f;
            rb.drag = 1.1f;
            rb.angularDrag = 3.5f;
            rb.centerOfMass = new Vector3(0f, -0.55f, 0.05f);
            car.AddComponent<DesertVehicleController>();

            var cameraGo = new GameObject("Chase Camera");
            var camera = cameraGo.AddComponent<Camera>();
            camera.fieldOfView = 67f;
            cameraGo.AddComponent<AudioListener>();
            var follow = cameraGo.AddComponent<DesertFollowCamera>();
            follow.target = car.transform;
            cameraGo.transform.position = new Vector3(0f, 6f, -30f);

            var sun = new GameObject("Desert Sun").AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.25f;
            sun.color = new Color(1f, 0.79f, 0.58f);
            sun.transform.rotation = Quaternion.Euler(35f, -28f, 0f);

            BuildHud(car);
            AddImportedKenneyProps(rng);
            AddImportedVehiclesAndSettlement();
            ApplyPolyHavenSandTexture(sand);

            EditorSceneManager.SaveScene(scene, ScenePath);
            AssetDatabase.SaveAssets();
            Debug.Log("[DesertHorizon] Showcase scene generated: " + ScenePath);
        }

        static void AddImportedKenneyProps(System.Random rng)
        {
            string[] guids = AssetDatabase.FindAssets("t:Model", new[] { "Assets/_Project/Art/ImportedFBX" });
            if (guids.Length == 0) return;
            var props = guids.Select(g => AssetDatabase.GUIDToAssetPath(g))
                .Where(p => p.IndexOf("cactus", StringComparison.OrdinalIgnoreCase) >= 0 ||
                            p.IndexOf("rock", StringComparison.OrdinalIgnoreCase) >= 0 ||
                            p.IndexOf("tree", StringComparison.OrdinalIgnoreCase) >= 0)
                .Take(30).ToArray();
            for (int i = 0; i < props.Length; i++)
            {
                var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(props[i]);
                if (!prefab) continue;
                var go = (GameObject)PrefabUtility.InstantiatePrefab(prefab);
                go.name = "Kenney - " + prefab.name;
                float side = i % 2 == 0 ? -1f : 1f;
                go.transform.position = new Vector3(side * (15f + (i % 6) * 7f), 0f, -20f + i * 8f);
                go.transform.localScale = Vector3.one * (1.5f + (i % 3) * 0.4f);
                foreach (var c in go.GetComponentsInChildren<Collider>()) UnityEngine.Object.DestroyImmediate(c);
            }
        }


        static void AddImportedVehiclesAndSettlement()
        {
            string[] guids = AssetDatabase.FindAssets("t:Model", new[] { "Assets/_Project/Art/ImportedFBX" });
            var paths = guids.Select(g => AssetDatabase.GUIDToAssetPath(g)).ToArray();
            var vehicles = paths.Where(p => p.IndexOf("car-kit", StringComparison.OrdinalIgnoreCase) >= 0).Take(5).ToArray();
            for (int i = 0; i < vehicles.Length; i++)
            {
                var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(vehicles[i]);
                if (!prefab) continue;
                var go = (GameObject)PrefabUtility.InstantiatePrefab(prefab);
                go.name = "Kenney CC0 parked vehicle - " + prefab.name;
                go.transform.position = new Vector3(i % 2 == 0 ? -18f : 18f, 0f, 22f + i * 34f);
                go.transform.rotation = Quaternion.Euler(0f, i % 2 == 0 ? 90f : -90f, 0f);
                go.transform.localScale = Vector3.one * 0.8f;
                foreach (var col in go.GetComponentsInChildren<Collider>()) UnityEngine.Object.DestroyImmediate(col);
            }
            var buildings = paths.Where(p => p.IndexOf("city-kit-suburban", StringComparison.OrdinalIgnoreCase) >= 0 &&
                p.IndexOf("building-type", StringComparison.OrdinalIgnoreCase) >= 0).Take(3).ToArray();
            for (int i = 0; i < buildings.Length; i++)
            {
                var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(buildings[i]);
                if (!prefab) continue;
                var go = (GameObject)PrefabUtility.InstantiatePrefab(prefab);
                go.name = "Kenney CC0 roadside settlement - " + prefab.name;
                go.transform.position = new Vector3(i == 1 ? 34f : -34f, 0f, 95f + i * 24f);
                go.transform.localScale = Vector3.one * 1.2f;
                foreach (var col in go.GetComponentsInChildren<Collider>()) UnityEngine.Object.DestroyImmediate(col);
            }
        }

        static void ApplyPolyHavenSandTexture(Material material)
        {
            string[] textures = AssetDatabase.FindAssets("t:Texture2D", new[] { "Assets/_Project/Art/PolyHaven/sand_01" });
            if (textures.Length == 0) return;
            var texture = AssetDatabase.LoadAssetAtPath<Texture2D>(AssetDatabase.GUIDToAssetPath(textures[0]));
            if (texture)
            {
                material.mainTexture = texture;
                material.mainTextureScale = new Vector2(18f, 18f);
            }
        }

        static void BuildHud(GameObject car)
        {
            var canvasGo = new GameObject("HUD", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            var canvas = canvasGo.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasGo.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920, 1080);
            var title = new GameObject("Title", typeof(RectTransform), typeof(Text));
            title.transform.SetParent(canvasGo.transform, false);
            var rect = title.GetComponent<RectTransform>();
            rect.anchorMin = new Vector2(0.04f, 0.88f); rect.anchorMax = new Vector2(0.6f, 0.98f);
            rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero;
            var text = title.GetComponent<Text>();
            text.text = "DESERT HORIZON   /   OPEN ROAD";
            text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.fontSize = 34; text.fontStyle = FontStyle.Bold; text.color = new Color(1f, 0.91f, 0.74f);
            text.alignment = TextAnchor.MiddleLeft;
            var hint = new GameObject("Controls", typeof(RectTransform), typeof(Text));
            hint.transform.SetParent(canvasGo.transform, false);
            var hr = hint.GetComponent<RectTransform>();
            hr.anchorMin = new Vector2(0.04f, 0.035f); hr.anchorMax = new Vector2(0.65f, 0.11f);
            hr.offsetMin = Vector2.zero; hr.offsetMax = Vector2.zero;
            var ht = hint.GetComponent<Text>();
            ht.text = "HOLD RIGHT SIDE TO ACCELERATE  •  LEFT / RIGHT EDGES TO STEER";
            var credit = new GameObject("Asset Credit", typeof(RectTransform), typeof(Text));
            credit.transform.SetParent(canvasGo.transform, false);
            var cr = credit.GetComponent<RectTransform>();
            cr.anchorMin = new Vector2(0.04f, 0.005f); cr.anchorMax = new Vector2(0.5f, 0.04f);
            cr.offsetMin = Vector2.zero; cr.offsetMax = Vector2.zero;
            var ct = credit.GetComponent<Text>();
            ct.text = "KENNEY CC0  •  POWERED BY POLY HAVEN";
            ct.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf"); ct.fontSize = 15;
            ct.color = new Color(1f, 0.91f, 0.74f); ct.alignment = TextAnchor.MiddleLeft;
            ht.font = Resources.GetBuiltinResource<Font>("Arial.ttf"); ht.fontSize = 22;
            ht.color = new Color(1f, 0.91f, 0.74f); ht.alignment = TextAnchor.MiddleLeft;
            var speed = new GameObject("Speed", typeof(RectTransform), typeof(Text));
            speed.transform.SetParent(canvasGo.transform, false);
            var sr = speed.GetComponent<RectTransform>();
            sr.anchorMin = new Vector2(0.78f, 0.04f); sr.anchorMax = new Vector2(0.97f, 0.16f);
            sr.offsetMin = Vector2.zero; sr.offsetMax = Vector2.zero;
            var st = speed.GetComponent<Text>();
            st.text = "000 KM/H"; st.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            st.fontSize = 36; st.fontStyle = FontStyle.Bold; st.color = Color.white;
            st.alignment = TextAnchor.MiddleRight;
            var hud = canvasGo.AddComponent<DesertHud>();
            hud.vehicle = car.GetComponent<DesertVehicleController>();
            hud.speedLabel = st;
        }

        static Material Mat(string name, Color color, float metallic = 0f, float smooth = 0.35f)
        {
            const string folder = "Assets/_Project/Materials";
            if (!AssetDatabase.IsValidFolder(folder)) AssetDatabase.CreateFolder("Assets/_Project", "Materials");
            string path = folder + "/" + name.Replace(" ", "") + ".mat";
            var existing = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (existing) return existing;
            var m = new Material(Shader.Find("Standard"));
            m.name = name; m.color = color; m.SetFloat("_Metallic", metallic); m.SetFloat("_Glossiness", smooth);
            AssetDatabase.CreateAsset(m, path);
            return m;
        }
        static void Cube(string name, Vector3 pos, Vector3 scale, Material mat)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.name = name; go.transform.position = pos; go.transform.localScale = scale;
            go.GetComponent<Renderer>().sharedMaterial = mat;
        }
        static void CubeChild(Transform parent, string name, Vector3 pos, Vector3 scale, Material mat)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.name = name; go.transform.SetParent(parent, false); go.transform.localPosition = pos; go.transform.localScale = scale;
            go.GetComponent<Renderer>().sharedMaterial = mat;
        }

        public static void PrepareAndBuildAndroid()
        {
            GenerateShowcaseScene();
            PlayerSettings.productName = "Desert Horizon";
            PlayerSettings.companyName = "Malik Studio";
            PlayerSettings.applicationIdentifier = "com.malik.deserthorizon";
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            PlayerSettings.Android.targetSdkVersion = AndroidSdkVersions.AndroidApiLevel34;
            PlayerSettings.bundleVersion = "1.0.0";
            EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);
            string format = GetArg("-buildFormat") ?? "apk";
            bool aab = format.Equals("aab", StringComparison.OrdinalIgnoreCase);
            string output = aab ? "build/Android/DesertHorizon.aab" : "build/Android/DesertHorizon.apk";
            Directory.CreateDirectory("build/Android");
            var options = new BuildPlayerOptions {
                scenes = new[] { ScenePath }, locationPathName = output,
                target = BuildTarget.Android, options = BuildOptions.None
            };
            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded || report.summary.totalErrors > 0)
                throw new Exception("Android build failed: " + report.summary.result + ", errors=" + report.summary.totalErrors);
            Debug.Log("[DesertHorizon] BUILD SUCCESS: " + output + " size=" + report.summary.totalSize);
            EditorApplication.Exit(0);
        }
        static string GetArg(string flag)
        {
            string[] args = Environment.GetCommandLineArgs();
            for (int i = 0; i < args.Length - 1; i++) if (args[i] == flag) return args[i + 1];
            return null;
        }
    }
}
#endif
