using ClinicaEntidades;
using ClinicaEntidades.DTO;

namespace ClinicaData.Contrato
{
    public interface IDoctorRepositorio
    {
        Task<List<Doctor>> Lista(int idTenant);
        Task<string> Guardar(Doctor objeto);
        Task<string> Editar(Doctor objeto);
        Task<int> Eliminar(int Id, int idTenant);
        Task<string> RegistrarHorario(DoctorHorario objeto);
        Task<List<DoctorHorario>> ListaDoctorHorario(int idTenant);
        Task<string> EliminarHorario(int Id, int idTenant);
        Task<List<FechaAtencionDTO>> ListaDoctorHorarioDetalle(int Id);
        Task<List<Cita>> ListaCitasAsignadas(int Id, int IdEstadoCita, int idTenant);
    }
}
