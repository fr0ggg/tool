-- OCCHI A MOLLA (stella O, shoot): gli occhi che schizzano fuori e tornano a posto restano. Al primo colpo e
-- poi ogni quattro, due OCCHIONI su molle lunghissime si allungano fin sopra il nemico: "BOING!". Le pupille
-- si guardano attorno, "DOVE SEI?"... "TI VEDO!" (il cerchio e' l'avviso), e gli occhi saltellano giu' come
-- due bastoni a molla, "BONK!" e "BONK!", poi le molle si riavvolgono di colpo: "ZOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLUE = Color3.fromRGB(60, 110, 230)
	local METAL = Color3.fromRGB(190, 195, 205)
	local RINGS = 6

	local function spy(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.molleT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local eyes = {}
		for i = 1, 2 do
			local ey = {
				s = (i == 1) and -1 or 1, out = 0, bonk = 0,
				ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cW, life = L }),
				pupil = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cB, neon = true, life = L }),
				rings = {},
			}
			for j = 1, RINGS do
				ey.rings[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.9, 0.9), color = METAL, mat = "Metal", life = L })
			end
			eyes[i] = ey
		end
		-- look = dove guardano le pupille
		local st = { look = P }
		S.loop(function(dt, t)
			if not eyes[1].ball.Parent then
				return false
			end
			local head = G.pos(u) + UP * 2.5
			for i = 1, 2 do
				local ey = eyes[i]
				local base = head + side * ey.s * 0.6
				local top = P + UP * (7 - ey.bonk * 5.5) + side * ey.s * 1.6
				local tip = base:Lerp(top, ey.out)
				local axis = tip - base
				for j = 1, RINGS do
					local f = j / (RINGS + 1)
					local p = base + axis * f + side * math.sin(f * math.pi * 6 + t * 10) * 0.25
					local ring = ey.rings[j]
					ring.CFrame = CFrame.lookAt(p, p + (axis.Magnitude > 0.05 and axis or UP)) * CFrame.Angles(0, math.pi / 2, 0)
				end
				ey.ball.CFrame = CFrame.new(tip)
				local lk = st.look - tip
				if lk.Magnitude > 0.05 then
					lk = lk.Unit
				else
					lk = -d
				end
				ey.pupil.CFrame = CFrame.new(tip + lk * 0.75)
			end
			return u.alive
		end, L)
		S.anim(0.45, function(a)
			eyes[1].out = S.ease.elastic(a)
			eyes[2].out = S.ease.elastic(a)
		end)
		S.show("label", G.pos(u) + UP * 6, { tx = "BOING!", c = cB, size = 0.9 })
		G.after(0.45, function()
			S.say(P + UP * 10, "DOVE SEI?", cB, 0.5)
			S.anim(0.4, function(a)
				st.look = P + UP * 7 + side * math.cos(a * 6) * 6 + d * math.sin(a * 6) * 6
			end, function()
				st.look = P
			end)
		end, "occhi cercano")
		G.after(0.85, function()
			S.say(P + UP * 10, "TI VEDO!", c, 0.6)
			S.warn(P, 4, 1.2, c)
		end, "occhi vedo")
		local function bonk(i, at, last)
			G.after(at, function()
				S.anim(0.3, function(a)
					eyes[i].bonk = math.sin(a * math.pi)
				end)
			end, "occhi salto")
			G.after(at + 0.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "BONK!", c = cW, size = 1 })
				S.hit(u, P, 4, 5 * k, { knock = last and 26 or 6, up = last and 10 or 0, stun = 0.35, fx = item.fx, bag = bag })
			end, "occhi bonk")
		end
		bonk(1, 1.4, false)
		bonk(2, 1.8, true)
		G.after(2.3, function()
			S.show("label", G.pos(u) + UP * 6, { tx = "ZOING!", c = cB, size = 1 })
			S.anim(0.2, function(a)
				eyes[1].out = 1 - a
				eyes[2].out = 1 - a
			end, function()
				for i = 1, 2 do
					S.remove(eyes[i].ball)
					S.remove(eyes[i].pupil)
					for j = 1, RINGS do
						S.remove(eyes[i].rings[j])
					end
				end
			end)
		end, "occhi tornano")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.molleT or 0) then
				return
			end
			spy(ps, item, w)
		end,
	}
end
