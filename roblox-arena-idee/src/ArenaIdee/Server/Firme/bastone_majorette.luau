-- BASTONE DA MAJORETTE (stella M, throw): il bastone che vola roteando e torna resta. In piu' un BASTONE
-- GIGANTE con i nastri colorati vola sopra il nemico facendo le capriole, poi si mette in orizzontale e
-- gira come l'ELICA di un elicottero: "GIRA, GIRA!". Scende (cerchio d'avviso), lo prende di striscio e lo
-- solleva in aria; poi si raddrizza in piedi e ricade di punta: "TUM!", e torna da te: "PRESO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIP = Color3.fromRGB(250, 250, 250)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(205, 210, 220)
			local cR1 = item.colors[2] or Color3.fromRGB(230, 60, 90)
			local cR2 = G.fxColor(item.fx, Color3.fromRGB(60, 140, 240))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = G.pos(u) + UP * 2
				local P = S.ground(e and G.pos(e) or (S.ground(O) + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local LEN, T = 7, 3.6
				local rod = S.part({ shape = "Cylinder", size = Vector3.new(LEN, 0.45, 0.45), color = cS, mat = "Metal", life = T })
				local ends = {
					S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = TIP, life = T }),
					S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = TIP, life = T }),
				}
				local rib = {
					S.part({ size = Vector3.new(2.6, 0.08, 0.5), color = cR1, mat = "Fabric", life = T }),
					S.part({ size = Vector3.new(2.6, 0.08, 0.5), color = cR2, mat = "Fabric", life = T }),
				}
				-- mode: "flip" capriole, "heli" elica, "pole" in piedi
				local st = { pos = O, mode = "flip", spin = 0, flap = 0 }
				S.loop(function(dt, t)
					if not rod.Parent then
						return false
					end
					local cf
					if st.mode == "flip" then
						st.spin = st.spin + dt * 14
						cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.spin, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					elseif st.mode == "heli" then
						st.spin = st.spin + dt * 16
						cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
					else
						cf = CFrame.new(st.pos) * CFrame.Angles(0, t * 3, math.pi / 2)
					end
					rod.CFrame = cf
					ends[1].CFrame = cf * CFrame.new(LEN / 2, 0, 0)
					ends[2].CFrame = cf * CFrame.new(-LEN / 2, 0, 0)
					local fl = math.sin(t * 25) * 0.25
					rib[1].CFrame = cf * CFrame.new(LEN / 2 + 1.4, 0, 0) * CFrame.Angles(0, 0, fl - 0.3)
					rib[2].CFrame = cf * CFrame.new(-LEN / 2 - 1.4, 0, 0) * CFrame.Angles(0, 0, -fl + 0.3)
					return t < T - 0.05
				end, T)
				S.say(u.model, "GIRA, BASTONE!", cR1, 0.7)
				S.warn(P, 5, 1.05, cR2)
				S.anim(0.6, function(a)
					st.pos = O:Lerp(P + UP * 6, a) + UP * (8 * a * (1 - a))
				end, function()
					st.mode = "heli"
					S.say(rod, "VRRRR!", cR2, 0.6)
					S.anim(0.45, function(a)
						st.pos = P + UP * (6 - 4.3 * S.ease.inOut(a))
					end)
				end)
				S.seq({
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "ELICA!", c = cR2, size = 1.1 })
						S.show("ring", P + UP * 1.5, { c = cR1, r = 5 })
						S.hit(u, P, 5, 5 * k, { knock = 6, up = 22, fx = item.fx, bag = rec })
						S.anim(0.6, function(a)
							st.pos = P + UP * (1.7 + 7 * a)
						end)
					end },
					{ 1.55, function()
						S.warn(P, 3.2, 0.75, cR1)
					end },
					{ 1.75, function()
						st.mode = "pole"
						S.anim(0.5, function(a)
							st.pos = P + UP * (8.7 - 5.2 * a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TUM!", c = cS, size = 1.3 })
							S.fx("thud", { pos = P, r = 3.2 })
							S.shake(P, 0.6)
							S.hit(u, P, 3.2, 7 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = rec })
							st.mode = "flip"
							local back = G.pos(u) + UP * 2.5
							S.anim(0.7, function(a)
								st.pos = (P + UP * 3.5):Lerp(back, a) + UP * (6 * a * (1 - a))
							end, function()
								S.say(u.model, "PRESO!", cR1, 0.5)
								S.fade(rod, 0.3)
								S.fade(ends[1], 0.3)
								S.fade(ends[2], 0.3)
								S.fade(rib[1], 0.3)
								S.fade(rib[2], 0.3)
							end)
						end)
					end },
				})
			end, "majorette")
		end,
	}
end
