import React, { useState, useRef, useEffect } from 'react';
import { useAuth } from '../../hooks/useAuth';

const UserMenu = ({ className = '' }) => {
  const { user, logout } = useAuth();
  const [isDropdownOpen, setIsDropdownOpen] = useState(false);
  const dropdownRef = useRef(null);

  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsDropdownOpen(false);
      }
    };

    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const handleLogout = async () => {
    setIsDropdownOpen(false);
    await logout();
  };

  if (!user) {
    return null;
  }

  return (
    <div className={`dropdown user-menu ${className}`} ref={dropdownRef}>
      <button
        className="btn btn-link dropdown-toggle d-flex align-items-center text-decoration-none"
        type="button"
        onClick={() => setIsDropdownOpen(!isDropdownOpen)}
        aria-expanded={isDropdownOpen}
      >
        <img
          src={user.avatar_url || '/default-avatar.png'}
          alt={user.name}
          className="rounded-circle me-2"
          width="32"
          height="32"
        />
        <span className="d-none d-md-inline">{user.name}</span>
      </button>

      <ul className={`dropdown-menu dropdown-menu-end ${isDropdownOpen ? 'show' : ''}`}>
        <li>
          <h6 className="dropdown-header">
            <div className="d-flex align-items-center">
              <img
                src={user.avatar_url || '/default-avatar.png'}
                alt={user.name}
                className="rounded-circle me-2"
                width="24"
                height="24"
              />
              <div>
                <div className="fw-bold">{user.name}</div>
                <small className="text-muted">{user.email}</small>
              </div>
            </div>
          </h6>
        </li>
        <li><hr className="dropdown-divider" /></li>
        <li>
          <a className="dropdown-item" href="/profile">
            <i className="bi bi-person me-2"></i>
            Meu Perfil
          </a>
        </li>
        <li>
          <a className="dropdown-item" href="/settings">
            <i className="bi bi-gear me-2"></i>
            Configurações
          </a>
        </li>
        {user.has_google_oauth && (
          <li>
            <a className="dropdown-item" href="/connected-accounts">
              <i className="bi bi-link me-2"></i>
              Contas Conectadas
            </a>
          </li>
        )}
        <li><hr className="dropdown-divider" /></li>
        <li>
          <button className="dropdown-item text-danger" onClick={handleLogout}>
            <i className="bi bi-box-arrow-right me-2"></i>
            Sair
          </button>
        </li>
      </ul>
    </div>
  );
};

export default UserMenu;