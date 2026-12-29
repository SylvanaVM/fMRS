from numpy import dot

# Model parameters
Parameters = {
    'conc' : {'dynamic': 'model_glm', 'params': [f'beta{i}' for i in range(3)]},
    'gamma' : {'dynamic': 'model_glm', 'params': [f'beta{i}' for i in range(3)]},
    'sigma' : 'fixed',
    'eps' : 'fixed',
    'baseline' : 'fixed',
    'Phi_0' : 'fixed',
    'Phi_1' : 'fixed'}

# Parameter bounds
Bounds = {
    'sigma': (0, None),
    'beta2': (0, None)}


# GLM
def model_glm(p, t):
    """Evaluate the GLM at each timepoint."""
    return dot(t, p)


# GLM gradient
def model_glm_grad(p, t):
    """Return the GLM gradient."""
    return t.T
