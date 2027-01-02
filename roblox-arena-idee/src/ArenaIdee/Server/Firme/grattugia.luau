-- GRATTUGIA (stella H, melee): grattugi come sempre. Al primo colpo e poi ogni quinto, una grattugia
-- gigante a quattro facce cade dal cielo sul nemico (cerchio d'avviso) e lo chiude dentro come una
-- casetta di metallo: "CLANG!". Poi sale e scende due volte grattando "GRAT! GRAT!" e dai buchi esce una
-- nevicata di formaggio. Alla fine vola via e lascia il nemico tutto spolverato di giallo: "SPOLVERATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local CHEESE = Color3.fromRGB(250, 220, 90)

	local function cage(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, CHEESE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local Wd, H = 4.4 * sz, 7.5 * sz
		local walls = {}
		for i = 1, 4 do
			walls[i] = S.part({ size = Vector3.new(Wd, H, 0.25), color = cS, mat = "DiamondPlate", life = 3 })
		end
		local top = S.part({ size = Vector3.new(Wd * 0.8, 0.3, Wd * 0.8), color = cS, mat = "Metal", life = 3 })
		local handle = S.part({ size = Vector3.new(0.5, 0.5, Wd * 0.9), color = Color3.fromRGB(40, 40, 45), life = 3 })
		local st = { y = 24, rot = 0 }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local cf = S.face(P + UP * (st.y + H / 2), d) * CFrame.Angles(0, st.rot, 0)
			for i = 1, 4 do
				walls[i].CFrame = cf * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, Wd / 2) * CFrame.Angles(-0.06, 0, 0)
			end
			top.CFrame = cf * CFrame.new(0, H / 2, 0)
			handle.CFrame = cf * CFrame.new(0, H / 2 + 1, 0)
			return true
		end, 3)
		S.warn(P, 2.8, 2.1, c)
		S.say(top, "IN GABBIA!", c, 0.6)
		local function grate(dmg, txt)
			S.anim(0.12, function(a)
				st.y = 2 * a
				st.rot = a * 0.4
			end, function()
				S.anim(0.1, function(a)
					st.y = 2 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (H + 2), { tx = txt, c = c, size = 1.1 })
					S.show("props", P + UP * H * 0.6, { mode = "cube", c = c, n = 12, size = 0.3 })
					S.hit(u, P, 2.8, dmg * k, { knock = 0, fx = item.fx, bag = w })
				end)
			end)
		end
		S.seq({
			{ 0.55, function()
				S.anim(0.3, function(a)
					st.y = 24 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (H + 2), { tx = "CLANG!", c = cS, size = 1.2 })
					S.fx("thud", { pos = P, r = 3 })
					local n, list = S.hit(u, P, 2.8, 4 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = w })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.4, 1, u)
					end
				end)
			end },
			{ 1.2, function()
				grate(4, "GRAT!")
			end },
			{ 1.6, function()
				grate(4, "GRAT! GRAT!")
			end },
			-- vola via e lo lascia spolverato
			{ 2.1, function()
				S.anim(0.4, function(a)
					st.y = 24 * a * a
					st.rot = 0.4 + a * 3
				end, function()
					S.remove(top)
					S.remove(handle)
					for i = 1, 4 do
						S.remove(walls[i])
					end
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPOLVERATO!", c = c, size = 1 })
				S.show("glyphs", P + UP * 3, { tx = "***", c = c, n = 8 })
				S.hit(u, P, 3.2, 4 * k, { knock = 24, up = 10, fx = item.fx, bag = w })
				if e.alive then
					S.show("tint", e, { c = c, dur = 1.5 })
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			cage(ps, item, w)
		end,
	}
end
