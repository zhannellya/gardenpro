using System;

namespace GardenPro.Models
{
    [Serializable]
    public class CartItem
    {
        public int ProductId { get; set; }
        public string Name { get; set; }
        public decimal Price { get; set; }
        public int Quantity { get; set; }
        public string ImageUrl { get; set; }

        public decimal LineTotal
        {
            get { return Price * Quantity; }
        }
    }
}
