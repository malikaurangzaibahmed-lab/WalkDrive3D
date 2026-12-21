using UnityEngine;

namespace DesertHorizon
{
    [RequireComponent(typeof(Rigidbody))]
    public sealed class DesertVehicleController : MonoBehaviour
    {
        [Header("Driving")]
        [SerializeField] float acceleration = 24f;
        [SerializeField] float reverseAcceleration = 12f;
        [SerializeField] float steeringRate = 92f;
        [SerializeField] float maxSpeed = 34f;
        [SerializeField] float drag = 1.1f;

        Rigidbody body;
        float throttle;
        float steer;

        public float SpeedKph => body == null ? 0f : body.velocity.magnitude * 3.6f;

        void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.mass = 1250f;
            body.drag = drag;
            body.angularDrag = 3.5f;
            body.interpolation = RigidbodyInterpolation.Interpolate;
            body.centerOfMass = new Vector3(0f, -0.55f, 0.05f);
        }

        void Update()
        {
            throttle = (Input.GetKey(KeyCode.W) || Input.GetKey(KeyCode.UpArrow) ? 1f : 0f)
                     - (Input.GetKey(KeyCode.S) || Input.GetKey(KeyCode.DownArrow) ? 1f : 0f);
            steer = (Input.GetKey(KeyCode.D) || Input.GetKey(KeyCode.RightArrow) ? 1f : 0f)
                  - (Input.GetKey(KeyCode.A) || Input.GetKey(KeyCode.LeftArrow) ? 1f : 0f);

            if (Input.touchCount > 0)
            {
                Touch t = Input.GetTouch(0);
                Vector2 p = t.position;
                float half = Screen.width * 0.5f;
                steer = p.x < half * 0.72f ? -1f : (p.x > half * 1.28f ? 1f : 0f);
                throttle = p.y < Screen.height * 0.45f ? -0.45f : 1f;
            }
        }

        void FixedUpdate()
        {
            float forwardSpeed = Vector3.Dot(body.velocity, transform.forward);
            float force = throttle >= 0f ? acceleration : reverseAcceleration;
            if (Mathf.Abs(forwardSpeed) < maxSpeed || Mathf.Sign(throttle) != Mathf.Sign(forwardSpeed))
                body.AddForce(transform.forward * (throttle * force), ForceMode.Acceleration);

            float speedFactor = Mathf.Clamp01(body.velocity.magnitude / 4f);
            float yaw = steer * steeringRate * speedFactor * Time.fixedDeltaTime;
            body.MoveRotation(body.rotation * Quaternion.Euler(0f, yaw, 0f));

            Vector3 lateral = Vector3.Project(body.velocity, transform.right);
            body.AddForce(-lateral * 2.4f, ForceMode.Acceleration);
        }
    }
}
