-- BIRILLO (stella L, trap): i tre birilli che crollano addosso restano. In piu' arriva saltellando un
-- BIRILLO GIGANTE con gli occhietti, si pianta accanto al nemico e tentenna "OPLA'... OPLA'..." (il cerchio
-- e' dove cadra'). Poi crolla di traverso: "TONK!". Ma e' un misirizzi: si rialza di scatto, "NON CADO
-- MAI!", dondola ancora... e ricade piu' forte: "TOOONK!". Alla fine fa un inchino e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(220, 30, 40)
	local INK = Color3.fromRGB(20, 20, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, cR)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + side * 3.2 * s
				local hitAt = Q - side * 3.1 * s
				local L = 3.6
				local VERT = CFrame.Angles(0, 0, math.pi / 2)
				-- i pezzi del birillo: { parte, spostamento dal piede }
				local bits = {
					{ S.part({ shape = "Ball", size = Vector3.new(2.6, 3.6, 2.6) * s, color = cW, life = L }), CFrame.new(0, 1.8 * s, 0) },
					{ S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.2, 1.2) * s, color = cW, life = L }), CFrame.new(0, 4.1 * s, 0) * VERT },
					{ S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.32, 1.32) * s, color = cR, life = L }), CFrame.new(0, 4 * s, 0) * VERT },
					{ S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.32, 1.32) * s, color = cR, life = L }), CFrame.new(0, 4.5 * s, 0) * VERT },
					{ S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7) * s, color = cW, life = L }), CFrame.new(0, 5.5 * s, 0) },
					{ S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35) * s, color = INK, life = L }), CFrame.new(-0.35 * s, 5.7 * s, 0.75 * s) },
					{ S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35) * s, color = INK, life = L }), CFrame.new(0.35 * s, 5.7 * s, 0.75 * s) },
				}
				-- th = inclinazione verso il nemico (pi/2 = sdraiato su di lui)
				local st = { at = O + d * 3, th = 0, wob = 0, bow = 0 }
				S.loop(function(dt, t)
					if not bits[1][1].Parent then
						return false
					end
					local th = st.th + math.sin(t * 9) * st.wob
					local base = S.face(st.at, d) * CFrame.Angles(0, 0, th) * CFrame.Angles(st.bow, 0, 0)
					for i = 1, #bits do
						bits[i][1].CFrame = base * bits[i][2]
					end
					return S.alive(rec)
				end, L)
				S.say(u.model, "VAI, BIRILLONE!", cR, 0.6)
				local from = st.at
				S.anim(0.55, function(a)
					st.at = from:Lerp(Q, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 2
				end, function()
					st.at = Q
					S.show("label", Q + UP * 8, { tx = "TOC TOC TOC", c = cW, size = 0.7 })
				end)
				S.warn(hitAt, 3.2 * s, 1.5, c)
				local function fall(dmg, word, up)
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.wob = 0
					local t0 = st.th
					S.anim(0.18, function(a)
						st.th = t0 + (math.pi / 2 - t0) * a * a
					end)
					G.after(0.18, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", hitAt + UP * 5, { tx = word, c = cR, size = 1.2 })
						S.fx("thud", { pos = hitAt, r = 4 })
						S.shake(hitAt, 0.7)
						S.hit(u, hitAt, 3.2 * s, dmg, { knock = 12, up = up, stun = 0.4, fx = item.fx, bag = rec })
					end, "birillo tonk")
				end
				S.seq({
					{ 0.6, function()
						st.wob = 0.18
						S.say(bits[5][1], "OPLA'... OPLA'...", cW, 0.8)
					end },
					{ 1.5, function() fall(7 * k, "TONK!", 4) end },
					-- si rialza come un misirizzi
					{ 1.9, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.5, function(a)
							st.th = math.pi / 2 * (1 - S.ease.elastic(a))
						end)
						S.say(bits[5][1], "NON CADO MAI!", cR, 0.9)
						S.warn(hitAt, 3.2 * s, 1, c)
					end },
					{ 2.4, function()
						st.wob = 0.3
					end },
					{ 2.9, function() fall(9 * k, "TOOONK!", 14) end },
					{ 3.3, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.4, function(a)
							st.th = math.pi / 2 * (1 - S.ease.out(a))
							st.bow = 0.5 * math.sin(a * math.pi)
						end, function()
							for i = 1, #bits do
								S.fade(bits[i][1], 0.3)
							end
							S.fx("poof", { c = cW, pos = Q + UP * 3, r = 3 })
						end)
					end },
				})
			end, "birillo")
		end,
	}
end
