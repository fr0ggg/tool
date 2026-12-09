-- SPADA GONFIABILE (stella M, melee): i colpi morbidi che fanno volare via con un BOING restano. Al primo
-- colpo e poi ogni quarto, gonfi la spada con due soffi ("FFFSSS... FFFSSS!") e diventa un SPADONE di
-- plastica lungo fino al nemico, tutto tremolante. Cala giu' a tutta forza, "BOOOING!", e lo fa
-- rimbalzare in alto come su un materasso. Poi il tappo salta: "PFFFRRRT!", la spada si sgonfia e vola
-- via a zig-zag come un palloncino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HILT = Color3.fromRGB(60, 60, 70)

	local function inflate(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 32)
		if not e then
			return
		end
		w.gonfBusy = G.now() + 3.2
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(250, 220, 40)
		local c2 = item.colors[2] or Color3.fromRGB(90, 200, 255)
		local c = G.fxColor(item.fx, c2)
		local T = 3.2
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local piv = O + d * 1.5 + UP * 2.5
		local len = math.clamp(Vector3.new(P.X - piv.X, 0, P.Z - piv.Z).Magnitude, 6, 22)
		local blade = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = c1, mat = "SmoothPlastic", life = T })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c1, life = T })
		local guard = S.part({ size = Vector3.new(4, 0.8, 0.8), color = c2, life = T })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = HILT, life = T })
		local st = { g = 0.15, ang = 0, piv = piv, wob = 1 }
		S.loop(function(dt, t)
			if not blade.Parent then
				return false
			end
			local L = len * st.g
			local th = 1.6 * st.g + 0.3
			local wob = math.sin(t * 16) * 0.06 * st.wob
			local base = CFrame.lookAt(st.piv, st.piv + d) * CFrame.Angles(math.pi / 2 - st.ang + wob, 0, 0)
			-- dopo la rotazione l'asse "avanti" della spada e' -Z
			blade.Size = Vector3.new(L, th, th)
			blade.CFrame = base * CFrame.new(0, 0, -L / 2 - 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			tip.Size = Vector3.new(th, th, th) * 1.05
			tip.CFrame = base * CFrame.new(0, 0, -L - 0.5)
			guard.CFrame = base * CFrame.new(0, 0, -0.3)
			grip.CFrame = base * CFrame.new(0, 0, 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, T)
		S.say(u.root, "FFFSSS...", c2, 0.4)
		S.anim(0.4, function(a)
			st.g = 0.15 + 0.35 * S.ease.elastic(a)
		end)
		G.after(0.45, function()
			S.say(u.root, "FFFSSS!", c2, 0.4)
			S.anim(0.4, function(a)
				st.g = 0.5 + 0.5 * S.ease.elastic(a)
			end)
		end, "gonfiabile soffio")
		S.warn(P, 4, 1.1, c)
		local mid = piv:Lerp(P, 0.5)
		mid = Vector3.new(mid.X, P.Y + 0.1, mid.Z)
		S.part({ size = Vector3.new(2.5, 0.1, len), color = c, neon = true, transp = 0.65, life = 1.2, cf = CFrame.lookAt(mid, mid + d) })
		G.after(0.9, function()
			S.anim(0.25, function(a)
				st.ang = a * a * math.pi / 2
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOOOING!", c = c1, size = 1.4 })
				S.show("ring", P + UP * 0.5, { c = c2, r = 5, n = 2 })
				S.shake(P, 0.5)
				S.hit(u, P, 4, 8 * k, { knock = 20, up = 26, fx = item.fx, bag = w })
				-- rimbalza su come una molla
				S.anim(0.5, function(a)
					st.ang = (math.pi / 2) * (1 - S.ease.elastic(a) * 0.8)
				end)
			end)
		end, "gonfiabile cala")
		G.after(1.9, function()
			if not blade.Parent then
				return
			end
			S.say(tip, "PFFFRRRT!", c1, 0.7)
			st.wob = 4
			local p0 = st.piv
			S.anim(1.1, function(a)
				st.g = 1 - a * 0.85
				st.ang = st.ang + 0.3
				st.piv = p0 + d * a * 6 + UP * a * 14 + Vector3.new(-d.Z, 0, d.X) * math.sin(a * 18) * 3
			end, function()
				S.show("glyphs", st.piv, { tx = "~", c = c2, n = 4 })
				for _, p in ipairs({ blade, tip, guard, grip }) do
					S.fade(p, 0.2)
				end
			end)
		end, "gonfiabile sgonfia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gonfBusy or 0) then
				return
			end
			inflate(ps, item, w)
		end,
	}
end
