using UnityEngine;

public class Hero : MonoBehaviour {
    private float speed = 5f;
    private Vector3 pos = new Vector3(0, 0, 0);

    public void Move(float h) {
        pos.x += h * speed * Time.deltaTime;
        pos.y += Input.GetAxis("Vertical") * speed * Time.deltaTime;
    }

    public string Describe() => "hero at " + pos.x + "," + pos.y;
}
