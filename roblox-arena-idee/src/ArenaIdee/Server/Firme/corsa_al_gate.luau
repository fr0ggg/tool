-- CORSA AL GATE (stella P, move): scatti col trolley dall'altra parte, come sempre. Poi sotto il nemico si
-- stende un TAPIS ROULANT dell'aeroporto, col corrimano nero e le strisce gialle che corrono, e lo porta via
-- tranquillo. "DIN DON!" fa l'altoparlante: "CAMBIO DI GATE!". Le strisce diventano rosse (l'avviso), il
-- nastro inchioda, gira al contrario a velocita' TURBO e lo spara fuori dalla parte da cui era salito: "ZOOOM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(60, 62, 70)
	local RAIL = Color3.fromRGB(20, 20, 24)
	local YEL = Color3.fromRGB(255, 205, 40)
	local LEN = 18

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if w or not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local bag = { item = item }
			local cA = item.colors[1] or Color3.fromRGB(220, 40, 50)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 60, 50))
			local L = 3
			G.after(0.2, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 70)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				-- il nastro parte un po' prima del nemico e lo porta in avanti
				local A = P - d * 6
				local B = A + d * LEN
				local F = S.face(A:Lerp(B, 0.5) + UP * 0.2, d)
				local st = { len = 0, speed = 7, red = false }
				local plate = S.part({ size = Vector3.new(5, 0.3, 1), color = DARK, mat = "DiamondPlate", life = L })
				local railL = S.part({ size = Vector3.new(0.4, 0.4, 1), color = RAIL, life = L })
				local railR = S.part({ size = Vector3.new(0.4, 0.4, 1), color = RAIL, life = L })
				local stripes = {}
				for i = 1, 5 do
					stripes[i] = S.part({ size = Vector3.new(4.6, 0.1, 0.5), color = YEL, neon = true, transp = 1, life = L })
				end
				local sign = S.part({ size = Vector3.new(4, 1.4, 0.3), color = RAIL, life = L, cf = S.face(A + UP * 5, d) })
				local off = 0
				local function onBelt(fn)
					local list = S.targets(u.team, A:Lerp(B, 0.5), LEN / 2 + 2)
					for j = 1, #list do
						local rel = G.pos(list[j].u) - A
						local along = rel:Dot(d)
						local lat = rel - d * along
						if along > -1.5 and along < LEN + 1 and Vector3.new(lat.X, 0, lat.Z).Magnitude < 3.4 then
							fn(list[j].u)
						end
					end
				end
				S.loop(function(dt, t)
					if not (plate.Parent and u.alive) then
						return false
					end
					local half = LEN * st.len / 2
					local cf = S.face(A + d * half + UP * 0.2, d)
					local l = math.max(0.2, LEN * st.len)
					plate.Size = Vector3.new(5, 0.3, l)
					plate.CFrame = cf
					railL.Size = Vector3.new(0.4, 0.4, l)
					railR.Size = railL.Size
					railL.CFrame = cf * CFrame.new(-2.7, 2.4, 0)
					railR.CFrame = cf * CFrame.new(2.7, 2.4, 0)
					if st.len >= 1 then
						off = (off + st.speed * dt) % (LEN / 5)
						for i = 1, 5 do
							local z = -LEN / 2 + (i - 1) * LEN / 5 + off
							stripes[i].CFrame = F * CFrame.new(0, 0.2, -z)
							stripes[i].Transparency = 0
							stripes[i].Color = st.red and c or YEL
						end
						-- in avanti piano piano: chi sta sopra viene portato
						if st.speed > 0 and math.floor(t * 4) ~= math.floor((t - dt) * 4) then
							onBelt(function(v)
								G.knock(v, d * st.speed * 1.4)
							end)
						end
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.len = a
				end)
				S.fx("build", { c = YEL, pos = P, r = 4 })
				S.say(P + UP * 7, "TAPIS ROULANT!", YEL, 0.7)
				S.seq({
					{ 0.5, function()
						S.show("label", A + UP * 7, { tx = "DIN DON!", c = Color3.fromRGB(240, 240, 240), size = 0.8 })
					end },
					{ 0.75, function()
						st.red = true
						S.say(sign, "CAMBIO DI GATE!", cA, 1)
						S.warn(A:Lerp(B, 0.2), 3.5, 0.8, c)
						S.warn(A:Lerp(B, 0.5), 3.5, 0.8, c)
						S.warn(A:Lerp(B, 0.8), 3.5, 0.8, c)
						-- il nastro inchioda
						S.anim(0.4, function(a)
							st.speed = 7 * (1 - a)
						end)
					end },
					{ 1.55, function()
						if not u.alive then
							return
						end
						st.speed = -40
						S.show("label", A + UP * 6, { tx = "ZOOOM!", c = cA, size = 1.3 })
						S.show("smoke", A + UP, { c = Color3.fromRGB(220, 220, 225), n = 6 })
						onBelt(function(v)
							S.hitOne(u, v, 10 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
							if v.alive then
								G.knock(v, -d * 55 + UP * 22)
							end
						end)
					end },
					{ 2.4, function()
						for _, p in ipairs({ plate, railL, railR, sign }) do
							S.fade(p, 0.4)
						end
						for i = 1, 5 do
							S.fade(stripes[i], 0.3)
						end
					end },
				})
			end, "corsa tapis")
		end,
	}
end
