import { DataTypes, Model, Optional } from 'sequelize';
import { sequelize } from '../config/instance';
import { UserAttributes } from '../interfaces/user';

type UserCreationAttributes = Optional<UserAttributes, 'id' | 'created_at'>;

class UserModel
  extends Model<UserAttributes, UserCreationAttributes>
  implements UserAttributes {
  declare id: number;
  declare username: string;
  declare email: string;
  declare password: string;
  declare created_at: Date;
}

UserModel.init(
  {
    id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      primaryKey: true,
      autoIncrement: true
    },
    username: {
      type: DataTypes.STRING(100),
      allowNull: false
    },
    email: {
      type: DataTypes.STRING(100),
      allowNull: false,
      unique: true
    },
    password: {
      type: DataTypes.STRING(255),
      allowNull: false
    },
    created_at: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW
    }
  },
  {
    sequelize,
    modelName: 'user',
    tableName: 'users',
    timestamps: false
  }
);

export default UserModel;
