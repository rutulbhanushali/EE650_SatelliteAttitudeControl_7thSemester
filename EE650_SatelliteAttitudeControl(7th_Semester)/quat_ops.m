function varargout = quat_ops(operation,varargin)
switch lower(operation)
    case "normalize"
        q = varargin{1};
        q = q/norm(q);
        if q(1) < 0
            q = -q;
        end
        varargout{1} = q;
    case "multiply"
        a = varargin{1};
        b = varargin{2};
        varargout{1} = [a(1)*b(1)-dot(a(2:4),b(2:4)); a(1)*b(2:4)+b(1)*a(2:4)+cross(a(2:4),b(2:4))];
    case "conjugate"
        q = varargin{1};
        varargout{1} = [q(1);-q(2:4)];
    case "error"
        qref = varargin{1};
        q = varargin{2};
        qe = quat_ops("multiply",quat_ops("conjugate",qref),q);
        qe = quat_ops("normalize",qe);
        if qe(1) < 0
            qe = -qe;
        end
        varargout{1} = qe;
    case "angle"
        qe = varargin{1};
        varargout{1} = 2*atan2(norm(qe(2:4)),abs(qe(1)));
    case "derivative"
        q = varargin{1};
        w = varargin{2};
        varargout{1} = 0.5*[-dot(q(2:4),w); q(1)*w+cross(q(2:4),w)];
    case "from_rotvec"
        v = varargin{1};
        a = norm(v);
        if a < 1e-12
            q = [1;0.5*v];
        else
            q = [cos(a/2);sin(a/2)*v/a];
        end
        varargout{1} = quat_ops("normalize",q);
    otherwise
        error("Unknown quaternion operation: %s",operation)
end
end
