-- TERGIVETRO (stella N, melee): la passata larga che fa scivolare via resta. Al primo colpo e poi ogni
-- quarto davanti a te scende un TERGIVETRO gigante e raccoglie l'acqua dal pavimento a passate, "RACCOGLI...
-- RACCOGLI...": le goccioline corrono tutte al centro e diventano una GOCCIONA tremolante. A terra si
-- accende la corsia fino al nemico, poi "SPINTA!": la gocciona rotola ballonzolando, travolge chi trova
-- e arrivata da lui si spiaccica: "SPLOSH!", tutti bagnati e lenti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 200, 255)
	local RUBBER = Color3.fromRGB(40, 40, 45)

	local function drop(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.gocciaT = G.now() + 2.9
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or Color3.fromRGB(60, 110, 220)
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 4)
		local L = 2.9
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.4, 0.4), color = cH, life = L })
		local blade = S.part({ size = Vector3.new(5, 0.9, 0.35), color = RUBBER, life = L })
		local blob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, transp = 0.25, mat = "Glass", life = L })
		-- sq = squeegee (posizione e angolo); g = grandezza della gocciona; at = dove sta la gocciona
		local st = { sx = -4, back = 2.5, g = 1, at = A + UP * 0.5, roll = 0 }
		S.loop(function(dt, t)
			if not blob.Parent then
				return false
			end
			local bp = A + side * st.sx - d * st.back + UP * 0.45
			local bcf = CFrame.lookAt(bp, bp + d)
			blade.CFrame = bcf
			handle.CFrame = bcf * CFrame.Angles(0.7, 0, 0) * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local wob = 1 + math.sin(t * 18) * 0.08
			local gx = st.g * (1 + 0.25 * math.abs(math.sin(st.roll)))
			blob.Size = Vector3.new(st.g * wob, st.g / wob * 0.85, gx)
			blob.CFrame = CFrame.lookAt(st.at + UP * st.g * 0.4, st.at + UP * st.g * 0.4 + d)
			return true
		end, L)
		S.say(A + UP * 5, "RACCOGLI... RACCOGLI...", cH, 0.9)
		-- tre passate: da sinistra, da destra, dal fondo
		local passes = { { -4, 0, 2.5, 2.5 }, { 4, 0, 2.5, 2.5 }, { 0, 0, 5, 1.3 } }
		for i = 1, 3 do
			local p = passes[i]
			S.seq({ { 0.05 + (i - 1) * 0.3, function()
				if not blob.Parent then
					return
				end
				S.anim(0.28, function(a)
					st.sx = p[1] + (p[2] - p[1]) * a
					st.back = p[3] + (p[4] - p[3]) * a
					st.g = 1 + (i - 1 + a) * 1.1
				end)
				S.show("props", A + side * p[1] * 0.6 + UP * 0.5, { c = c, n = 4, mode = "ball", size = 0.35 })
			end } })
		end
		local stop = P - d * 1.5
		local len = (stop - A).Magnitude
		local lane = S.part({ size = Vector3.new(3.4, 0.12, math.max(1, len)), cf = CFrame.lookAt((A + stop) / 2 + UP * 0.1, stop + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.6 })
		S.seq({
			{ 0.85, function()
				S.warn(P, 5, 1.2, c)
			end },
			{ 1.45, function()
				if not (u.alive and blob.Parent) then
					return
				end
				S.show("label", A + UP * 5, { tx = "SPINTA!", c = cH, size = 1 })
				S.fade(lane, 0.5)
				S.anim(0.15, function(a)
					st.back = 1.3 - 1.3 * a
				end)
				local seen = {}
				local prev = st.at
				S.anim(0.55, function(a)
					local cur = A:Lerp(stop, a) + UP * 0.5 * math.abs(math.sin(a * math.pi * 3))
					st.at = cur
					st.roll = a * 12
					S.sweep(u, prev, cur, 2.2, 4 * k, { knock = 10, slow = 1, fx = item.fx, bag = bag }, seen)
					prev = cur
				end)
			end },
			{ 2.05, function()
				if not (u.alive and blob.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOSH!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.show("props", P + UP, { c = c, n = 10, mode = "ball", size = 0.5 })
				S.hit(u, P, 5, 8 * k, { knock = 20, up = 6, slow = 2, fx = item.fx, bag = bag })
				S.anim(0.2, function(a)
					st.g = 4.3 * (1 + a)
					blob.Transparency = 0.25 + 0.75 * a
				end)
				S.fade(handle, 0.5)
				S.fade(blade, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gocciaT or 0) then
				return
			end
			drop(ps, item, w)
		end,
	}
end
