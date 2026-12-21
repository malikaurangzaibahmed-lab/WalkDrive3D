using UnityEngine;
using UnityEngine.UI;

namespace DesertHorizon
{
    public sealed class DesertHud : MonoBehaviour
    {
        public DesertVehicleController vehicle;
        public Text speedLabel;
        void Update()
        {
            if (vehicle && speedLabel)
                speedLabel.text = Mathf.RoundToInt(vehicle.SpeedKph).ToString("000") + " KM/H";
        }
    }
}
