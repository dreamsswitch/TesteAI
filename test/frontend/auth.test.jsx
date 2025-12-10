import React from 'react';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { BrowserRouter } from 'react-router-dom';
import '@testing-library/jest-dom';
import { AuthProvider, useAuth } from '../contexts/AuthContext';

// Mock axios
jest.mock('axios');
import axios from 'axios';

// Mock console.error to avoid noise in tests
const originalError = console.error;
beforeAll(() => {
  console.error = jest.fn();
});

afterAll(() => {
  console.error = originalError;
});

// Test component to access auth context
const TestComponent = () => {
  const { user, isAuthenticated, login, logout, loading } = useAuth();

  return (
    <div>
      <div data-testid="loading">{loading ? 'loading' : 'not loading'}</div>
      <div data-testid="authenticated">{isAuthenticated ? 'authenticated' : 'not authenticated'}</div>
      {user && <div data-testid="user-name">{user.name}</div>}
      <button onClick={login}>Login</button>
      <button onClick={logout}>Logout</button>
    </div>
  );
};

const renderWithProvider = (component) => {
  return render(
    <BrowserRouter>
      <AuthProvider>
        {component}
      </AuthProvider>
    </BrowserRouter>
  );
};

describe('Authentication Context', () => {
  beforeEach(() => {
    localStorage.clear();
    jest.clearAllMocks();
    delete axios.defaults.headers.common['Authorization'];
  });

  test('should initialize with loading state', () => {
    axios.get.mockRejectedValue(new Error('Not authenticated'));

    renderWithProvider(<TestComponent />);

    expect(screen.getByTestId('loading')).toHaveTextContent('loading');
  });

  test('should handle successful authentication', async () => {
    const mockUser = {
      id: 1,
      name: 'Test User',
      email: 'test@example.com',
      avatar_url: 'https://example.com/avatar.jpg'
    };

    axios.get.mockResolvedValue({
      data: {
        success: true,
        user: mockUser,
        auth_token: 'mock_token'
      }
    });

    renderWithProvider(<TestComponent />);

    await waitFor(() => {
      expect(screen.getByTestId('loading')).toHaveTextContent('not loading');
    });

    expect(screen.getByTestId('authenticated')).toHaveTextContent('authenticated');
    expect(screen.getByTestId('user-name')).toHaveTextContent('Test User');
    expect(axios.defaults.headers.common['Authorization']).toBe('Bearer mock_token');
    expect(localStorage.getItem('auth_token')).toBe('mock_token');
  });

  test('should handle authentication failure', async () => {
    axios.get.mockRejectedValue(new Error('Authentication failed'));

    renderWithProvider(<TestComponent />);

    await waitFor(() => {
      expect(screen.getByTestId('loading')).toHaveTextContent('not loading');
    });

    expect(screen.getByTestId('authenticated')).toHaveTextContent('not authenticated');
    expect(screen.queryByTestId('user-name')).not.toBeInTheDocument();
  });

  test('should handle logout', async () => {
    const mockUser = {
      id: 1,
      name: 'Test User',
      email: 'test@example.com'
    };

    axios.get.mockResolvedValue({
      data: {
        success: true,
        user: mockUser,
        auth_token: 'mock_token'
      }
    });

    axios.post.mockResolvedValue({
      data: { success: true }
    });

    renderWithProvider(<TestComponent />);

    await waitFor(() => {
      expect(screen.getByTestId('authenticated')).toHaveTextContent('authenticated');
    });

    // Click logout button
    fireEvent.click(screen.getByText('Logout'));

    await waitFor(() => {
      expect(screen.getByTestId('authenticated')).toHaveTextContent('not authenticated');
    });

    expect(screen.queryByTestId('user-name')).not.toBeInTheDocument();
    expect(axios.defaults.headers.common['Authorization']).toBeUndefined();
    expect(localStorage.getItem('auth_token')).toBeNull();
  });

  test('should redirect to Google OAuth on login', () => {
    axios.get.mockRejectedValue(new Error('Not authenticated'));

    // Mock window.location
    delete window.location;
    window.location = { href: '' };

    renderWithProvider(<TestComponent />);

    // Click login button
    fireEvent.click(screen.getByText('Login'));

    expect(window.location.href).toBe('/auth/google_oauth2');
  });

  test('should use token from localStorage on mount', () => {
    localStorage.setItem('auth_token', 'existing_token');

    const mockUser = {
      id: 1,
      name: 'Test User',
      email: 'test@example.com'
    };

    axios.get.mockResolvedValue({
      data: {
        success: true,
        user: mockUser,
        auth_token: 'existing_token'
      }
    });

    renderWithProvider(<TestComponent />);

    expect(axios.defaults.headers.common['Authorization']).toBe('Bearer existing_token');
  });

  test('should clear token from localStorage and headers on logout', async () => {
    const mockUser = {
      id: 1,
      name: 'Test User',
      email: 'test@example.com'
    };

    axios.get.mockResolvedValue({
      data: {
        success: true,
        user: mockUser,
        auth_token: 'mock_token'
      }
    });

    axios.post.mockResolvedValue({
      data: { success: true }
    });

    localStorage.setItem('auth_token', 'mock_token');

    renderWithProvider(<TestComponent />);

    await waitFor(() => {
      expect(screen.getByTestId('authenticated')).toHaveTextContent('authenticated');
    });

    // Click logout button
    fireEvent.click(screen.getByText('Logout'));

    await waitFor(() => {
      expect(screen.getByTestId('authenticated')).toHaveTextContent('not authenticated');
    });

    expect(localStorage.getItem('auth_token')).toBeNull();
    expect(axios.defaults.headers.common['Authorization']).toBeUndefined();
  });
});