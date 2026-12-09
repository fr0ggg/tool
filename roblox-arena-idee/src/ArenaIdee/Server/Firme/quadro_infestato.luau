-- QUADRO INFESTATO (stella L, strike): accanto al nemico compare sospeso un vecchio ritratto con due
-- occhioni che lo seguono dappertutto: "TI TENGO D'OCCHIO!". Poi "POP! POP!": gli occhi saltano fuori
-- dalla cornice come palline e gli rimbalzano addosso tre volte, inseguendolo (ogni rimbalzo ha il suo
-- cerchio d'avviso dove cadranno), l'ultimo con un "BOING!" piu' forte. Infine tornano al loro posto
-- e il ritratto fa l'occhiolino: "VISTO? HIHI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local BLACK = Color3.fromRGB(20, 20, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cF = item.colors[2] or Color3.fromRGB(220, 180, 70)
			local c = G.fxColor(item.fx, Color3.fromRGB(150, 90, 220))
			local L = 4.2
			local st = { out = false }
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				st.e = e
				local P = S.ground(e and G.pos(e) or (spot + dir * 10))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local F = P + Vector3.new(-d.Z, 0, d.X) * 5 + UP * 5
				local ok, pic = pcall(S.model, item, { height = 5 })
				if not ok or not pic then
					pic = S.part({ size = Vector3.new(4, 5, 0.4), color = cF, mat = "Wood" })
				end
				S.remove(pic, L)
				local face = S.face(F, -d)
				S.place(pic, face)
				S.fx("spawn", { c = c, pos = F, r = 3 })
				local front = face * CFrame.new(0, 0.6, -0.5)
				st.home = { (front * CFrame.new(-0.8, 0, 0)).Position, (front * CFrame.new(0.8, 0, 0)).Position }
				st.pos = { st.home[1], st.home[2] }
				st.eyes, st.pups = {}, {}
				for i = 1, 2 do
					st.eyes[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = WHITE, life = L })
					st.pups[i] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = BLACK, life = L })
				end
				S.say(pic, "TI TENGO D'OCCHIO!", c, 1)
				S.loop(function(dt, t)
					if not S.alive(rec) then
						return false
					end
					local look = (st.e and st.e.alive) and G.pos(st.e) or P
					for i = 1, 2 do
						local ep, pp = st.eyes[i], st.pups[i]
						if ep.Parent and pp.Parent then
							local p = st.pos[i]
							ep.CFrame = CFrame.new(p)
							local to = look - p
							to = to.Magnitude > 0.1 and to.Unit or -d
							pp.CFrame = CFrame.new(p + to * 0.45)
							if st.wink and i == 1 then
								pp.Size = Vector3.new(0.55, 0.1, 0.55)
							end
						end
					end
					return true
				end, L)
				-- tre rimbalzi che inseguono il nemico
				local function bounce(n, dmg, opts)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local tgt = (st.e and st.e.alive) and S.ground(G.pos(st.e)) or P
					local r = (n == 3) and 3.6 or 2.8
					S.warn(tgt, r, 0.6, c)
					for i = 1, 2 do
						local from = st.pos[i]
						local side = (i == 1) and -0.7 or 0.7
						local to = tgt + Vector3.new(-d.Z, 0, d.X) * side + UP * 0.7
						S.anim(0.6, function(a)
							st.pos[i] = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
						end)
					end
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", tgt + UP * 4, { tx = (n == 3) and "BOING!" or "TOC!", c = WHITE, size = (n == 3) and 1.3 or 0.9 })
						S.fx("pop", { c = c, pos = tgt, r = r })
						S.hit(u, tgt, r, dmg * k, opts)
					end, "quadro rimbalzo")
				end
				S.seq({
					{ 0.7, function()
						if S.alive(rec) then
							S.say(pic, "POP! POP!", c, 0.6)
						end
						bounce(1, 4, { knock = 5, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						bounce(2, 4, { knock = 5, fx = item.fx, bag = rec })
					end },
					{ 2.1, function()
						bounce(3, 9, { knock = 18, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, 2 do
							local from = st.pos[i]
							local to = st.home[i]
							S.anim(0.5, function(a)
								st.pos[i] = from:Lerp(to, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
							end)
						end
					end },
					{ 3.45, function()
						st.wink = true
						if pic.Parent then
							S.say(pic, "VISTO? HIHI!", c, 0.7)
						end
					end },
					{ 3.9, function()
						for i = 1, 2 do
							S.fade(st.eyes[i], 0.25)
							S.fade(st.pups[i], 0.25)
						end
						if pic.Parent then
							S.fade(pic, 0.3)
						end
					end },
				})
			end, "quadro infestato")
		end,
	}
end
