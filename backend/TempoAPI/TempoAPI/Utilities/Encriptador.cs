using System.Security.Cryptography;
using System.Text;

namespace TempoAPI.Utilities
{
    public static class Encriptador
    {
        public static string ConvertirSHA256(string texto)
        {
            if (string.IsNullOrEmpty(texto)) return "";

            using (SHA256 sha256 = SHA256.Create())
            {
                // Convertir el texto a bytes
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(texto));

                // Convertir los bytes a string hexadecimal
                StringBuilder builder = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                {
                    builder.Append(bytes[i].ToString("x2"));
                }
                return builder.ToString();
            }
        }
    }
}