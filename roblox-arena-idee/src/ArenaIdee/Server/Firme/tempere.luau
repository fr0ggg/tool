-- TEMPERE (stella K, throw): i barattoli di tempera volano come sempre. In piu' sotto il nemico si stende
-- un FOGLIO da disegno gigante: tre barattoli si rovesciano sulla meta' libera, "PLIC! PLOC! PLUC!", e
-- sull'altra meta' (dove sta lui) si accende il cerchio. "PIEGA!": il foglio si chiude a libro e lo
-- schiaccia nel colore fresco, "SPLOTCH!". Quando si riapre, la macchia doppia e' diventata una
-- FARFALLA colorata, che sbatte le ali e vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 238)
	local DEF = { Color3.fromRGB(230, 50, 50), Color3.fromRGB(50, 90, 230), Color3.fromRGB(250, 210, 40) }
	local SPOTS = { { 1.4, -2 }, { 3, 0.6 }, { 1.8, 2.4 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or DEF[1], item.colors[2] or DEF[2], item.colors[3] or DEF[3] }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				-- la piega passa accanto al nemico: lui sta al centro della meta' sinistra
				local hinge = S.face(P, d) * CFrame.new(3, 0.1, 0)
				local L = 3.3
				local leftHalf = S.part({ size = Vector3.new(6, 0.1, 8), color = PAPER, life = L, cf = hinge * CFrame.new(-3, 0, 0) })
				local rightHalf = S.part({ size = Vector3.new(6, 0.1, 8), color = PAPER, life = L })
				local blobs = {}
				local st = { fold = 0 }
				local function halfCF()
					return hinge * CFrame.Angles(0, 0, st.fold) * CFrame.new(3, 0.03, 0)
				end
				S.loop(function(dt, t)
					if not rightHalf.Parent then
						return false
					end
					local h = halfCF()
					rightHalf.CFrame = h
					for i = 1, #blobs do
						local b = blobs[i]
						if b.p.Parent then
							b.p.CFrame = h * CFrame.new(b.x - 3, 0.08, b.z) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 6, "UN FOGLIO BIANCO...", PAPER, 0.7)
				S.warn(P, 3.5, 1.3, c)
				for i = 1, 3 do
					G.after(0.15 + (i - 1) * 0.22, function()
						if not (S.alive(rec) and rightHalf.Parent) then
							return
						end
						local sp = SPOTS[i]
						local target = (hinge * CFrame.new(sp[1], 0, sp[2])).Position
						local jar = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.4, 1.4), color = cols[i], life = 1, cf = CFrame.new(target + UP * 5) })
						S.anim(0.2, function(a)
							jar.CFrame = CFrame.new(target + UP * 5) * CFrame.Angles(0, 0, math.pi / 2 + a * math.pi)
						end)
						G.after(0.2, function()
							if not rightHalf.Parent then
								return
							end
							blobs[#blobs + 1] = { p = S.part({ shape = "Cylinder", size = Vector3.new(0.08, 2.2, 2.2), color = cols[i], life = L - 0.4 }), x = sp[1], z = sp[2] }
							S.show("label", target + UP * 3, { tx = ({ "PLIC!", "PLOC!", "PLUC!" })[i], c = cols[i], size = 0.7 })
							S.fade(jar, 0.3)
						end)
					end, "tempere barattolo")
				end
				S.seq({
					{ 1.0, function()
						S.show("label", P + UP * 7, { tx = "PIEGA!", c = cols[2], size = 1 })
						S.anim(0.3, function(a)
							st.fold = math.pi * a * a
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SPLOTCH!", c = cols[1], size = 1.3 })
						S.show("props", P + UP * 1, { c = cols[1], c2 = cols[3], n = 8, mode = "ball" })
						S.hit(u, P, 3.6, 9 * k, { knock = 4, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 1.65, function()
						S.anim(0.3, function(a)
							st.fold = math.pi * (1 - a)
						end)
						-- la stampa a specchio sulla meta' sinistra
						for i = 1, 3 do
							local sp = SPOTS[i]
							S.part({ shape = "Cylinder", size = Vector3.new(0.08, 2.2, 2.2), color = cols[i], life = 1.5, cf = hinge * CFrame.new(-sp[1], 0.08, sp[2]) * CFrame.Angles(0, 0, math.pi / 2) })
						end
					end },
					{ 2.0, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FARFALLA!", c = cols[3], size = 1.1 })
						local body = S.part({ size = Vector3.new(0.4, 0.4, 2.2), color = Color3.fromRGB(40, 30, 30), life = 1.3 })
						local wl = S.part({ size = Vector3.new(2.6, 0.1, 2.4), color = cols[1], life = 1.3 })
						local wr = S.part({ size = Vector3.new(2.6, 0.1, 2.4), color = cols[2], life = 1.3 })
						local base = hinge * CFrame.new(0, 0.5, 0)
						S.anim(1.2, function(a)
							local cf = base * CFrame.new(0, a * 9, -a * 3)
							local flap = math.sin(a * 30) * 0.9
							body.CFrame = cf
							wl.CFrame = cf * CFrame.Angles(0, 0, flap) * CFrame.new(-1.4, 0, 0)
							wr.CFrame = cf * CFrame.Angles(0, 0, -flap) * CFrame.new(1.4, 0, 0)
						end)
						S.show("sparkle", P + UP * 3, { c = cols[3], n = 8 })
					end },
					{ 2.6, function()
						S.fade(leftHalf, 0.5)
						S.fade(rightHalf, 0.5)
						for i = 1, #blobs do
							if blobs[i].p.Parent then
								S.fade(blobs[i].p, 0.4)
							end
						end
					end },
				})
			end, "tempere")
		end,
	}
end
