-- ASCIA LASER (stella L, melee): la piroetta con l'ascia rovente resta. Al primo colpo e poi ogni quattro
-- attorno al nemico spuntano tre ALBERELLI di luce, messi a triangolo. Un'ascia laser gigante vola da un
-- albero all'altro e li taglia, "TOC!", e ognuno cade proprio verso il nemico: "CADE L'ALBERO!" (la striscia
-- accesa per terra mostra dove si abbatte). Alla fine i tronchi si sbriciolano in legnetti di luce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local GREEN = Color3.fromRGB(90, 255, 140)
	local TRUNK = Color3.fromRGB(255, 170, 70)
	local H = 6.5

	local function chop(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 32)
		if not e then
			return
		end
		w.alberiT = G.now() + 3.6
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local trees = {}
		for i = 1, 3 do
			local a = math.atan2(d.Z, d.X) + math.pi + (i - 1) * 2 * math.pi / 3 + 0.5
			local o = Vector3.new(math.cos(a), 0, math.sin(a))
			local B = S.ground(P + o * 7)
			trees[i] = {
				B = B,
				look = CFrame.lookAt(B, B - o),
				ang = 0,
				h = 0,
				trunk = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.9, 0.9), color = TRUNK, neon = true, transp = 0.2, life = L }),
				crown = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = GREEN, neon = true, transp = 0.3, life = L }),
				strip = S.part({ size = Vector3.new(1.2, 0.1, 7), color = c, neon = true, transp = 0.6, cf = CFrame.lookAt(B:Lerp(P, 0.5) + UP * 0.1, P), life = L }),
			}
		end
		local axe = S.part({ size = Vector3.new(0.35, 4, 0.35), color = Color3.fromRGB(60, 60, 70), mat = "Metal", life = L })
		local blade = S.part({ size = Vector3.new(0.2, 1.8, 1.8), color = c, neon = true, life = L })
		local ax = { pos = G.pos(u) + UP * 3, spin = 0 }
		S.loop(function(dt)
			if not axe.Parent then
				return false
			end
			for i = 1, 3 do
				local t = trees[i]
				local cf = t.look * CFrame.Angles(-t.ang, 0, 0)
				t.trunk.CFrame = cf * CFrame.new(0, H * t.h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				t.trunk.Size = Vector3.new(math.max(0.1, H * t.h), 0.9, 0.9)
				t.crown.CFrame = cf * CFrame.new(0, H * t.h + 0.8, 0)
			end
			ax.spin = ax.spin + 14 * (dt or 0.03)
			local acf = CFrame.new(ax.pos) * CFrame.Angles(ax.spin, 0, 0)
			axe.CFrame = acf
			blade.CFrame = acf * CFrame.new(0, 1.4, 0.9)
			return true
		end, L)
		S.anim(0.35, function(a)
			for i = 1, 3 do
				trees[i].h = S.ease.back(a)
			end
		end)
		S.warn(P, 3.5, 0.9, c)
		local dmg = { 4, 4, 7 }
		for i = 1, 3 do
			local t = trees[i]
			local at = 0.45 + (i - 1) * 0.55
			S.seq({
				{ at - 0.3, function()
					local from = ax.pos
					S.anim(0.28, function(a)
						ax.pos = from:Lerp(t.B + UP * 2, a) + UP * 2 * math.sin(a * math.pi)
					end)
				end },
				{ at, function()
					if not u.alive then
						return
					end
					S.show("label", t.B + UP * 4, { tx = "TOC!", c = c, size = 0.8 })
					S.show("sparkle", t.B + UP * 2, { c = TRUNK, n = 5 })
					if i == 1 then
						S.say(P + UP * 8, "CADE L'ALBERO!", GREEN, 1)
					end
					S.anim(0.45, function(a)
						t.ang = (math.pi / 2) * a * a
					end, function()
						if not u.alive then
							return
						end
						S.fx("thud", { pos = P, r = 3 })
						S.shake(P, 0.4)
						S.show("label", P + UP * 5, { tx = (i == 3) and "LEGNATA!" or "TONF!", c = GREEN, size = 0.9 })
						S.hit(u, P, 3.5, dmg[i] * k, { knock = (i == 3) and 20 or 2, up = (i == 3) and 18 or 0, fx = item.fx, bag = w })
						if i < 3 then
							S.warn(P, 3.5, 0.55, c)
						end
					end)
				end },
			})
		end
		S.seq({
			{ 2.7, function()
				for i = 1, 3 do
					local t = trees[i]
					S.show("props", P:Lerp(t.B, 0.5) + UP, { c = TRUNK, n = 5, mode = "cyl" })
					S.fade(t.trunk, 0.3)
					S.fade(t.crown, 0.3)
					S.fade(t.strip, 0.3)
				end
				local from = ax.pos
				S.anim(0.4, function(a)
					ax.pos = from:Lerp(G.pos(u) + UP * 3, a) + UP * 3 * math.sin(a * math.pi)
				end)
				S.fade(axe, 0.4)
				S.fade(blade, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.alberiT or 0) then
				return
			end
			chop(ps, item, w)
		end,
	}
end
