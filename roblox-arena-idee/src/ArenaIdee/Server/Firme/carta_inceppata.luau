-- CARTA INCEPPATA (stella O, trap): i due fogli appiccicosi restano. In piu' accanto al nemico salta fuori
-- una stampante che gratta "CRRK... CRRK..." con la lucina rossa che lampeggia: "CARTA INCEPPATA!". Dalla
-- fessura sputa un foglio lunghissimo a fisarmonica che gli fa il giro attorno per terra (l'avviso)... poi
-- lo risucchia di colpo, "SRRRRP!": il cappio di carta si stringe e lo lascia incollato. Per finire la
-- stampante tossisce e gli sputa addosso la pallina di carta stropicciata: "PTUH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local GREY = Color3.fromRGB(120, 125, 135)
	local RED = Color3.fromRGB(255, 50, 50)
	local DARK = Color3.fromRGB(30, 30, 35)
	local N = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cW = item.colors[1] or WHITE
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, RED)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P - d * 6 + side * 3)
				local f = G.flatDir(B, P)
				if f.Magnitude < 0.1 then
					f = d
				end
				local R = 5 * sz
				local L = 3.6
				local body = S.part({ size = Vector3.new(3.2, 1.6, 2.4), color = cG, life = L })
				local lid = S.part({ size = Vector3.new(3.2, 0.3, 2.4), color = cW, life = L })
				local slot = S.part({ size = Vector3.new(2.4, 0.25, 0.2), color = DARK, life = L })
				local light = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = RED, neon = true, life = L })
				local sheets = {}
				for i = 1, N do
					sheets[i] = S.part({ size = Vector3.new(1.5, 0.08, 1.3), color = cW, mat = "Fabric", life = L, transp = 1 })
				end
				-- rise = stampante che sale, jit = tremolio, r = raggio del cappio, out[i] = foglio uscito, suck = risucchio
				local st = { rise = 0, jit = 0, r = R, out = {}, suck = 0 }
				for i = 1, N do
					st.out[i] = 0
				end
				local exitP = B + UP * 1.1 + f * 1.3
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local j = Vector3.new(math.sin(t * 60), 0, math.cos(t * 47)) * 0.12 * st.jit
					local base = S.face(B + UP * (0.8 * st.rise - 0.9 * (1 - st.rise)) + j, f)
					body.CFrame = base
					lid.CFrame = base * CFrame.new(0, 0.95, 0)
					slot.CFrame = base * CFrame.new(0, 0.3, -1.22)
					light.CFrame = base * CFrame.new(1.1, 0.95, -1)
					light.Transparency = (math.sin(t * 18) > 0) and 0 or 0.8
					exitP = (base * CFrame.new(0, 0.3, -1.4)).Position
					for i = 1, N do
						local o = st.out[i]
						local s = sheets[i]
						if o <= 0 then
							s.Transparency = 1
						else
							s.Transparency = 0
							local a = i / N * 2 * math.pi + t * 0.6
							local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * 0.4
							local pos = exitP:Lerp(ring, o) + UP * (3 * 4 * o * (1 - o))
							pos = pos:Lerp(exitP, st.suck)
							local tilt = (i % 2 == 0) and 0.5 or -0.5
							s.CFrame = CFrame.new(pos) * CFrame.Angles(0, -a, tilt)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				st.jit = 1
				S.show("label", B + UP * 4, { tx = "CRRK... CRRK...", c = cG, size = 0.8 })
				S.seq({
					{ 0.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(B + UP * 1.5, "CARTA INCEPPATA!", RED, 1)
						S.warn(P, R, 1.25, c)
						for i = 1, N do
							G.after(0.04 * i, function()
								S.anim(0.4, function(a)
									st.out[i] = S.ease.out(a)
								end)
							end, "carta esce")
						end
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SRRRRP!", c = cW, size = 1.2 })
						S.anim(0.3, function(a)
							st.r = R - (R - 1.2) * a * a
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local n, list = S.hit(u, P, R, 7 * k, { knock = 5, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "sticky", 1.6)
						end
						S.show("props", P + UP, { c = cW, n = 6, mode = "cube" })
						S.anim(0.35, function(a)
							st.suck = a
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jit = 2
						S.say(B + UP * 1.5, "COF... COF...", cG, 0.6)
						-- la pallina mira dove sta il nemico adesso (nuovo avviso)
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 3, 0.65, cW)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cW, mat = "Fabric", life = 1.2 })
						S.fly(ball, exitP, P + UP * 1, 0.5, 4, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "PTUH!", c = c, size = 1.3 })
							S.fx("pop", { c = cW, pos = P + UP, r = 3 })
							S.hit(u, P, 3, 4 * k, { knock = 18, fx = item.fx, bag = rec })
							S.fade(ball, 0.3)
						end, 3)
					end },
					{ 3.1, function()
						st.jit = 0
						for _, p in ipairs({ body, lid, slot, light }) do
							S.fade(p, 0.4)
						end
						for i = 1, N do
							S.remove(sheets[i])
						end
					end },
				})
			end, "carta_inceppata")
		end,
	}
end
