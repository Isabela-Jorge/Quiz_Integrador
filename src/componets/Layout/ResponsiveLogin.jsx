export default function ResponsiveLayout({ children, className = "" }) {
  return (
    <main className="min-h-screen w-full bg-[#edf5ff] p-2 sm:p-4 md:p-6">
      <div
        className={`w-full max-w-[1380px] min-h-[calc(100vh-32px)] mx-auto bg-white rounded-2xl md:rounded-[28px] shadow-[0_15px_50px_rgba(30,100,180,0.15)] overflow-hidden ${className}`}
      >
        {children}
      </div>
    </main>
  );
}
