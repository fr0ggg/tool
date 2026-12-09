-- BALLERINA MECCANICA (stella N, aura): le piroette che fanno perdere l'orientamento restano. In piu' la
-- ballerina del carillon, con la chiavetta che gira sulla schiena, scivola sulle punte in un giro tondo
-- attorno al nemico e lascia per terra un NASTRO rosa ("UN, DUE, TRE..."): il nastro e' l'avviso. Quando
-- il giro si chiude il nastro si alza e si avvolge stretto attorno a lui facendolo girare come una
-- trottola: "GIRA GIRA!". Poi lei fa l'inchino e la chiavetta si ferma: "TLIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 200)
	local GOLD = Color3.fromRGB(240, 200, 80)
	local NS = 10
	local R = 4.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PINK
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.6
				local ok, doll = pcall(S.model, item, { height = 3 })
				if not ok or not doll then
					doll = S.part({ size = Vector3.new(1, 3, 1), color = cP })
				end
				S.remove(doll, L)
				local key = S.part({ size = Vector3.new(0.2, 0.9, 0.9), color = cG, mat = "Metal", life = L })
				local rib = {}
				for i = 1, NS do
					rib[i] = S.part({ size = Vector3.new(0.6, 0.15, 3), color = cP, neon = true, transp = 1, life = L })
				end
				-- ang = dove si trova lei sul giro, rr = raggio del nastro, keySpd = velocita' della chiavetta
				local st = { ang = 0, rr = R, lift = 0, spin = 0, keySpd = 14, bow = 0, drawn = 0, twist = 0 }
				S.loop(function(dt, t)
					if not (key.Parent and doll.Parent) then
						return false
					end
					local a = st.ang
					local pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 1.2) + UP * 0.2
					local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
					local cf = S.face(pos + UP * 1.5, tang) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(-st.bow, 0, 0)
					S.place(doll, cf)
					key.CFrame = cf * CFrame.new(0, 0.4, 0.7) * CFrame.Angles(t * st.keySpd, 0, 0)
					for i = 1, NS do
						local ra = (i - 0.5) * 2 * math.pi / NS + st.twist
						local p = P + Vector3.new(math.cos(ra), 0, math.sin(ra)) * st.rr + UP * (0.15 + st.lift * (0.6 + (i % 3) * 0.7))
						rib[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(ra), 0, math.cos(ra)))
						rib[i].Size = Vector3.new(0.6, 0.15, math.max(0.4, 2.9 * st.rr / R))
						if i <= st.drawn then
							rib[i].Transparency = 0.15
						end
					end
					return true
				end, L)
				S.fx("spawn", { c = cP, pos = P + Vector3.new(R + 1.2, 0, 0), r = 2 })
				S.say(doll, "UN, DUE, TRE...", cP, 1.2)
				S.warn(P, R, 1.7, c)
				-- giro tondo sulle punte: il nastro si disegna dietro di lei
				S.anim(1.3, function(a)
					st.ang = a * 2 * math.pi
					st.spin = a * 10
					st.drawn = math.floor(a * NS + 0.5)
				end, function()
					st.drawn = NS
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "GIRA GIRA!", c = cP, size = 1.2 })
					S.anim(0.35, function(a)
						st.rr = R - (R - 1.2) * S.ease.out(a)
						st.lift = a
						st.twist = a * 6
					end, function()
						S.hit(u, P, R + 0.5, 7 * k, { knock = 4, fx = item.fx, bag = rec })
						local list = S.targets(u.team, P, R + 0.5)
						for i = 1, #list do
							S.status(list[i].u, "confuse", 2)
						end
						S.show("confetti", P + UP * 3, { c = cP, c2 = cG, n = 12 })
						S.anim(0.6, function(a)
							st.twist = 6 + a * 12
						end, function()
							for i = 1, NS do
								if rib[i].Parent then
									S.fade(rib[i], 0.3)
								end
							end
						end)
					end)
					-- l'inchino e la chiavetta che si ferma
					G.after(0.5, function()
						S.anim(0.4, function(a)
							st.bow = math.sin(a * math.pi) * 0.7
							st.keySpd = 14 * (1 - a)
						end)
						S.say(key, "TLIN!", cG, 0.6)
					end, "ballerina inchino")
					G.after(1.4, function()
						if doll.Parent then
							S.fade(doll, 0.4)
						end
					end, "ballerina via")
				end)
			end, "ballerina mira")
		end,
	}
end
