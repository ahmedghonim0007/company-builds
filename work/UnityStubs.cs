namespace UnityEngine {
  public class MonoBehaviour { public void Start() {} public void Update() {} }
  public class Vector3 { public float x, y, z; public Vector3(float a, float b, float c){x=a;y=b;z=c;} }
  public class GameObject { public string name; public GameObject(string n){name=n;} }
  public static class Input { public static float GetAxis(string a) => 0f; }
  public static class Time { public static float deltaTime => 0.016f; }
}
