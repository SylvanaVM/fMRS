from numpy import dot

# Model parameters
Parameters = {
    'conc' : {'dynamic': 'model_glm', 'params': [f'beta{i}' for i in range(3)]},
    'gamma' : 'fixed',
    'sigma' : {'dynamic': 'model_glm', 'params': [f'beta{i}' for i in range(3)]},
    'eps' : 'fixed',
    'baseline' : 'fixed',
    'Phi_0' : 'fixed',
    'Phi_1' : 'fixed'}

# Parameter bounds
Bounds = {
    'gamma': (0, None),
    'beta2': (0, None)}


# GLM
def model_glm(p, t):
    """Evaluate the GLM at each timepoint."""
    return dot(t, p)


# GLM gradient
def model_glm_grad(p, t):
    """Return the GLM gradient."""
    return t.T
