export interface UserAttributes {
  id: number;
  username: string;
  email: string;
  password: string;
  created_at: Date;
}

export interface UserCreationAttributes {
  username: string;
  email: string;
  password: string;
  created_at?: Date;
}

export interface PublicUser {
  id: number;
  username: string;
  email: string;
  created_at?: Date;
}

export interface SignupBody {
  username: string;
  email: string;
  password: string;
}

export interface SigninBody {
  email: string;
  password: string;
}
