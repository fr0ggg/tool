-- CESTINO (stella S, trap): il cestino dove il nemico infila il piede e saltella resta. In piu' sopra di
-- lui plana dondolando un foglio di carta gigante (il cerchio e' l'avviso), lo avvolge e "CRUNCH!" lo
-- accartoccia in una pallona di carta. Poco piu' in la' spunta un cestino dell'ufficio che si sposta di
-- qua e di la' per prenderla: la pallona vola ad arco, gira sul bordo... "DENTRO!". Ma il cestino ci
-- ripensa: "QUESTO NON VA QUI!", trema tutto e la risputa fuori in alto: "PTU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(248, 248, 240)
	local MESH = Color3.fromRGB(120, 125, 135)
	local DARK = Color3.fromRGB(40, 40, 45)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[1] or MESH
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local Bn = S.ground(P + d * 9)
		local L = 3.9
		local sheet = S.part({ size = Vector3.new(7, 0.1, 7), color = PAPER, mat = "SmoothPlastic", life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(5.5, 5.5, 5.5), color = PAPER, mat = "Slate", transp = 1, life = L })
		local bin = S.part({ shape = "Cylinder", size = Vector3.new(4, 4, 4), color = cM, mat = "DiamondPlate", transp = 1, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.5, 4.5), color = DARK, mat = "Metal", transp = 1, life = L })
		local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.6, 3.6), color = DARK, transp = 1, life = L })
		local st = { sy = 13, bx = 0, rise = 0, wob = 0, bp = nil }
		S.loop(function(dt, t)
			if not sheet.Parent then
				return false
			end
			if st.sy then
				sheet.CFrame = S.face(P + UP * st.sy + side * math.sin(t * 5) * 1.5, d) * CFrame.Angles(math.sin(t * 7) * 0.3, 0, math.cos(t * 5) * 0.25)
			end
			if st.bp then
				ball.CFrame = CFrame.new(st.bp) * CFrame.Angles(t * 3, t * 2, 0)
			end
			local BC = S.face(Bn + side * st.bx - UP * 4.5 * (1 - st.rise), d) * CFrame.Angles(0, 0, math.sin(t * 30) * st.wob)
			bin.CFrame = BC * CFrame.new(0, 2, 0) * V
			rim.CFrame = BC * CFrame.new(0, 4, 0) * V
			inner.CFrame = BC * CFrame.new(0, 3.9, 0) * V
			return u.alive
		end, L)
		S.warn(P, 3.8, 0.85, c)
		S.anim(0.8, function(a)
			st.sy = 13 - 9 * a
		end)
		local held = false
		S.seq({
			{ 0.85, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.sy = nil
				sheet.Transparency = 1
				ball.Transparency = 0
				st.bp = P + UP * 2.8
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = PAPER, size = 1 })
				local n = S.hit(u, P, 3.8, 4 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
				held = n > 0
				for _, p in ipairs({ bin, rim, inner }) do
					p.Transparency = 0
				end
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
			end },
			{ 1.0, function()
				S.warn(P, 4, 0.75, c)
				S.anim(0.7, function(a)
					st.bx = math.sin(a * math.pi * 3) * 2 * (1 - a)
				end)
				S.say(rim, "QUI! QUI!", cM, 0.6)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.hit(u, P - d * 3, 4, 7 * k, { knock = 26, up = 22, fx = item.fx, bag = rec })
				local A = st.bp
				local Z = Bn + UP * 5
				S.anim(0.55, function(a)
					st.bp = A:Lerp(Z, a) + UP * 9 * math.sin(a * math.pi)
				end, function()
					local R0 = Bn + UP * 5.2
					S.anim(0.4, function(a)
						local ang = a * math.pi * 3
						st.bp = R0 + (side * math.cos(ang) + d * math.sin(ang)) * 1.8 * (1 - a) - UP * 2.5 * a * a
					end, function()
						ball.Transparency = 1
						S.say(rim, "DENTRO!", c, 0.6)
						S.show("confetti", Bn + UP * 5, { c = PAPER, n = 12 })
					end)
				end)
			end },
			{ 2.45, function()
				S.warn(Bn, 5, 0.75, c)
				st.wob = 0.12
			end },
			{ 2.6, function()
				S.say(rim, "QUESTO NON VA QUI!", cM, 0.7)
			end },
			{ 3.2, function()
				st.wob = 0
				if not (S.alive(rec) and u.alive) then
					return
				end
				ball.Transparency = 0
				S.show("label", Bn + UP * 7, { tx = "PTU!", c = cM, size = 1.2 })
				S.hit(u, Bn, 5, 6 * k, { knock = 12, up = 24, fx = item.fx, bag = rec })
				local A = Bn + UP * 4
				S.anim(0.5, function(a)
					st.bp = A + UP * 14 * a + side * 6 * a
				end, function()
					S.fade(ball, 0.15)
				end)
			end },
			{ 3.5, function()
				for _, p in ipairs({ bin, rim, inner, sheet }) do
					S.fade(p, 0.3)
				end
			end },
		})
		if held then
			return
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "cestino")
		end,
	}
end
