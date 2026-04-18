namespace ClinicaWeb.Models.DTOs
{
    public class VMAgendaPublicaReserva
    {
        public int IdTenant { get; set; }
        public string Cedula { get; set; } = null!;
        public string Nombre { get; set; } = null!;
        public string Apellido { get; set; } = null!;
        public string Correo { get; set; } = null!;
        public int IdDoctorHorarioDetalle { get; set; }
        public string FechaCita { get; set; } = null!;
    }
}
