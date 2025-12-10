import { useAuth } from '../contexts/AuthContext';

export const useAuth = () => {
  const authContext = useAuth();

  if (!authContext) {
    throw new Error('useAuth must be used within an AuthProvider');
  }

  return authContext;
};

export default useAuth;