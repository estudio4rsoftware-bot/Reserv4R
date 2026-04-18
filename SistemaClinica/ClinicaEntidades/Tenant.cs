namespace ClinicaEntidades
{
    public class Tenant
    {
        public int IdTenant { get; set; }
        public string Nombre { get; set; } = null!;
        public string NIT { get; set; } = null!;
        public string Direccion { get; set; } = null!;
        public string Telefono { get; set; } = null!;
        public bool Activo { get; set; }
        public string FechaCreacion { get; set; } = null!;
    }
}
