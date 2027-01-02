-- SPAZZOLA PER LA SCHIENA (stella N, melee): i colpi col manico lungo restano. Al primo colpo e poi ogni
-- quattro il manico si allunga a cannocchiale, "CLAC CLAC CLAC... PROLUNGA!", fino alla schiena del nemico
-- e gliela strofina tra le bolle di sapone: "GRAT GRAT!". Poi la spazzola si alza di lato (a terra si
-- accende l'arco) e passa come un tergicristallo gigante: "SPAZZOLATA!", spazza via tutti quelli davanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local BEIGE = Color3.fromRGB(235, 220, 185)
	local SOAP = Color3.fromRGB(235, 245, 255)

	local function rot(d, a)
		local c, s = math.cos(a), math.sin(a)
		return Vector3.new(d.X * c - d.Z * s, 0, d.X * s + d.Z * c)
	end

	local function scrub(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cB = item.colors[2] or BEIGE
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local me = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local dist = math.clamp((P - me).Magnitude, 4, 30)
		local A = me + UP * 0.5
		local L = 3
		local segs = {}
		for i = 1, 3 do
			segs[i] = S.part({ size = Vector3.new(0.6 - i * 0.1, 0.6 - i * 0.1, 1), color = cW:Lerp(Color3.new(1, 1, 1), i * 0.12), mat = "Wood", life = L })
		end
		local head = S.part({ size = Vector3.new(2.6, 0.9, 1.3), color = cW, mat = "Wood", life = L })
		local bristles = S.part({ size = Vector3.new(2.4, 0.6, 1.1), color = cB, mat = "Fabric", life = L })
		local st = { len = 1.5, yaw = 0, wig = 0, lift = 0 }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local rd = rot(d, st.yaw + math.sin(t * 22) * st.wig)
			local tip = A + rd * st.len + UP * st.lift
			for i = 1, 3 do
				local a0 = A:Lerp(tip, (i - 1) / 3.2)
				local a1 = A:Lerp(tip, i / 3)
				local l = math.max(0.2, (a1 - a0).Magnitude)
				segs[i].Size = Vector3.new(segs[i].Size.X, segs[i].Size.Y, l)
				segs[i].CFrame = CFrame.lookAt((a0 + a1) / 2, a1)
			end
			local hc = CFrame.lookAt(tip, tip + rd)
			head.CFrame = hc
			bristles.CFrame = hc * CFrame.new(0, -0.7, 0)
			return true
		end, L)
		S.warn(P, 3.5, 1.2, c)
		S.show("glyphs", A + UP * 3, { tx = "CLAC", c = cW, mode = "rise", n = 3 })
		S.anim(0.5, function(a)
			st.len = 1.5 + (dist - 1.5) * S.ease.out(a)
		end, function()
			S.say(head, "PROLUNGA!", cW, 0.5)
		end)
		local function grat()
			if not u.alive then
				return
			end
			S.show("props", P + UP * 3, { c = SOAP, n = 6, mode = "ball" })
			S.show("label", P + UP * 5, { tx = "GRAT GRAT!", c = cB, size = 0.9 })
			S.hit(u, P, 3.5, 3 * k, { knock = 1, slow = 1, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.55, function()
				st.wig = 0.08
			end },
			{ 0.85, grat },
			{ 1.15, grat },
			{ 1.25, function()
				st.wig = 0
				S.say(head, "E ORA... SPAZZOLATA!", cW, 0.7)
				for i = -2, 2 do
					S.warn(S.ground(me + rot(d, i * 0.45) * dist), 2.6, 0.75, c)
				end
				S.anim(0.5, function(a)
					st.yaw = -1.1 * S.ease.out(a)
					st.lift = 1.5 * a
				end)
			end },
			{ 2.0, function()
				S.anim(0.3, function(a)
					st.yaw = -1.1 + 2.2 * S.ease.inOut(a)
					st.lift = 1.5 * (1 - a)
				end)
			end },
			{ 2.12, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SWOOSH!", c = cB, size = 1.3 })
				S.show("props", P + UP * 2, { c = SOAP, n = 10, mode = "ball" })
				S.cone(u, me, d, dist + 4, 130, 8 * k, { knock = 28, up = 6, fx = item.fx, bag = w })
			end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.len = dist * (1 - a) + 1
				end)
				for i = 1, 3 do
					S.fade(segs[i], 0.6)
				end
				S.fade(head, 0.6)
				S.fade(bristles, 0.6)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			scrub(ps, item, w)
		end,
	}
end
