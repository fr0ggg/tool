-- PELLICOLA (stella M, throw): la bobina che rotola e lega i piedi resta. In piu' parte una seconda
-- BOBINA GIGANTE che rotola sotto il nemico e lo supera, srotolando dietro di se' un lungo nastro di
-- fotogrammi steso per terra come un tappeto ("SRRRRR..."). Il nastro e' l'avviso: la bobina si ferma,
-- "FINE DEL RULLO!"... poi "RIAVVOLGI!": il nastro viene tirato via di colpo da sotto i piedi e chi ci
-- sta sopra fa un capitombolo per aria, mentre la bobina se lo riavvolge tutto e se ne va saltellando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(235, 230, 210)
	local NF = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or Color3.fromRGB(25, 25, 30)
			local cR = item.colors[2] or Color3.fromRGB(190, 195, 205)
			local c = G.fxColor(item.fx, FRAME)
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
				local A = O + d * 3
				local Z = P + d * 7
				local len = (Z - A).Magnitude
				local L = 3.8
				local reel = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 5, 5), color = cR, mat = "Metal", life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.2, 2.2), color = cF, life = L })
				local strip = S.part({ size = Vector3.new(3, 0.12, 0.2), color = cF, life = L })
				local frames = {}
				for i = 1, NF do
					frames[i] = S.part({ size = Vector3.new(2, 0.14, 1.6), color = FRAME, neon = true, transp = 0.3, life = L })
					frames[i].CFrame = CFrame.new(A + UP * -5)
				end
				local st = { f = 0, t0 = 0, roll = 0, hop = 0, go = 0 }
				local function lay()
					local head = A:Lerp(Z, st.f)
					local tail = A:Lerp(Z, st.t0)
					local l = math.max(0.2, len * (st.f - st.t0))
					strip.Size = Vector3.new(3, 0.12, l)
					strip.CFrame = CFrame.lookAt((tail + head) / 2 + UP * 0.1, head + d + UP * 0.1)
					for i = 1, NF do
						local fi = (i - 0.5) / NF
						if frames[i].Parent then
							if fi >= st.t0 and fi <= st.f then
								frames[i].CFrame = CFrame.lookAt(A:Lerp(Z, fi) + UP * 0.12, Z + d + UP * 0.12)
							else
								frames[i].CFrame = CFrame.new(A + UP * -5)
							end
						end
					end
					local rp = head + d * st.go + UP * (2.5 + st.hop)
					reel.CFrame = CFrame.lookAt(rp, rp + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.roll, 0, 0)
					hub.CFrame = reel.CFrame
				end
				lay()
				S.say(reel, "SRRRRR...", cR, 0.8)
				S.anim(0.8, function(a)
					st.f = a
					st.roll = a * 14
					lay()
				end)
				G.after(0.5, function()
					S.warn(P, 3.5, 1.3, c)
				end, "pellicola avviso")
				S.seq({
					{ 0.9, function()
						S.say(reel, "FINE DEL RULLO!", FRAME, 0.7)
						S.show("count", reel, { n = 2, tx = "RIAVVOLGI!", c = FRAME })
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "RIAVVOLGI!", c = FRAME, size = 1.2 })
						S.sweep(u, A, Z, 2.5, 9 * k, { knock = 8, up = 22, stun = 0.6, slow = 2, fx = item.fx, bag = rec }, {})
						S.anim(0.35, function(a)
							st.t0 = a
							st.roll = 14 - a * 20
							lay()
						end)
						S.show("glyphs", P + UP * 3, { tx = "?!", c = FRAME, n = 4, mode = "spin" })
					end },
					{ 2.3, function()
						-- la bobina se ne va saltellando
						S.anim(0.8, function(a)
							st.hop = math.abs(math.sin(a * math.pi * 3)) * 2
							st.roll = -6 + a * 10
							st.go = a * 8
							lay()
						end, function()
							S.fade(reel, 0.3)
							S.fade(hub, 0.3)
							S.remove(strip)
							for i = 1, NF do
								S.remove(frames[i])
							end
						end)
						S.say(reel, "ALLA PROSSIMA!", cR, 0.6)
					end },
				})
			end, "pellicola")
		end,
	}
end
