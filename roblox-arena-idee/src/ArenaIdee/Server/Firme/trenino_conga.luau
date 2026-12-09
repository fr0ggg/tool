-- TRENINO DELLA FESTA (stella M, summon): i quattro ballerini partono in fila a trenino come sempre. In piu'
-- l'ultimo della fila lancia un FESTONE colorato verso il nemico: "ATTACCATI!" (il cerchio e' l'avviso). Chi
-- viene preso si ritrova in coda al trenino e deve ballare per forza: "UN! DUE! TRE!", un saltello a ogni
-- battuta con le mani in aria. Poi la fila fa "LA FRUSTA!": il festone schiocca e lo lancia lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PALETTE = {
		Color3.fromRGB(255, 90, 160), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 200, 255), Color3.fromRGB(120, 230, 110),
	}
	local NB = 9

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cP = item.colors[1] or PALETTE[1]
			local cY = item.colors[2] or PALETTE[2]
			local c = G.fxColor(item.fx, cP)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				if not e then
					return
				end
				local function tail()
					for i = #rec.units, 1, -1 do
						local x = rec.units[i]
						if x and x.alive and x.model and x.model.Parent then
							return x
						end
					end
					return u
				end
				local P = S.ground(G.pos(e))
				local L = 3.4
				local beads = {}
				for i = 1, NB do
					beads[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = PALETTE[(i - 1) % 4 + 1], neon = true, life = L })
				end
				local st = { reach = 0, crack = 0, tgt = nil }
				S.loop(function(dt, t)
					if not (beads[1].Parent and S.alive(rec)) then
						return false
					end
					local A = G.pos(tail()) + UP * 2.5
					local B = P + UP * 1.5
					if st.tgt and st.tgt.alive then
						B = G.pos(st.tgt) + UP * 1.5
					end
					local side = (B - A).Magnitude > 0.1 and (B - A).Unit:Cross(UP) or Vector3.new(1, 0, 0)
					for i = 1, NB do
						local f = (i / NB) * st.reach
						local wave = math.sin(f * math.pi) * (1.2 + st.crack * 4) * math.sin(t * 10 + i * 0.8)
						beads[i].CFrame = CFrame.new(A:Lerp(B, f) + UP * (math.sin(f * math.pi) * 1.5) + side * wave)
						beads[i].Transparency = (st.reach < 0.05) and 1 or 0
					end
					return true
				end, L)
				local lead = rec.units[1]
				if lead and lead.model then
					S.say(lead.model, "TUTTI IN FILA!", cY, 0.8)
				end
				for i = 1, #rec.units do
					local x = rec.units[i]
					if x and x.model then
						pcall(S.pose, x.model, "ArmL", CFrame.Angles(0, 0, math.rad(150)), 0.3)
						pcall(S.pose, x.model, "ArmR", CFrame.Angles(0, 0, math.rad(-150)), 0.3)
					end
				end
				S.warn(P, 3.8, 0.75, c)
				S.anim(0.7, function(a)
					st.reach = S.ease.out(a)
				end)
				local hooked = {}
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "ATTACCATI!", c = cY, size = 1.1 })
						local _, list = S.hit(u, P, 3.8, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for n = 1, #(list or {}) do
							hooked[#hooked + 1] = list[n].u
							S.status(list[n].u, "confuse", 2.2, 1, u)
						end
						st.tgt = hooked[1]
						if not st.tgt then
							st.reach = 0
						end
					end },
				})
				-- tre battute di ballo forzato: il festone attaccato a lui e il cerchio sotto i piedi avvisano
				local beats = { { 1.3, "UN!" }, { 1.75, "DUE!" }, { 2.2, "TRE!" } }
				for b = 1, #beats do
					G.after(beats[b][1] - 0.5, function()
						if st.tgt and st.tgt.alive then
							S.warn(S.ground(G.pos(st.tgt)), 3, 0.5, c)
						end
					end, "trenino avviso")
					G.after(beats[b][1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for n = 1, #hooked do
							local t = hooked[n]
							if t.alive then
								S.show("label", G.pos(t) + UP * 5, { tx = beats[b][2], c = PALETTE[b + 1], size = 0.9 })
								S.show("glyphs", G.pos(t) + UP * 3, { tx = "♪♫", c = PALETTE[b + 1], n = 3, mode = "burst" })
								S.hitOne(u, t, 2 * k, { knock = 0, up = 7, fx = item.fx, bag = rec })
							end
						end
					end, "trenino battuta")
				end
				G.after(2.25, function()
					if st.tgt and st.tgt.alive then
						S.warn(S.ground(G.pos(st.tgt)), 4, 0.6, c)
						S.say(beads[NB], "LA FRUSTA!", cY, 0.6)
					end
					S.anim(0.6, function(a)
						st.crack = a
					end)
				end, "trenino frusta avviso")
				G.after(2.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for n = 1, #hooked do
						local t = hooked[n]
						if t.alive then
							S.show("label", G.pos(t) + UP * 6, { tx = "SCIOOOC!", c = cP, size = 1.3 })
							S.show("confetti", G.pos(t) + UP * 3, { c = cP, c2 = cY, n = 14 })
							S.hitOne(u, t, 7 * k, { knock = 30, up = 12, stun = 0.4, fx = item.fx, bag = rec })
						end
					end
					st.tgt = nil
					st.reach = 0
					for i = 1, NB do
						S.remove(beads[i], 0.05)
					end
					for i = 1, #rec.units do
						local x = rec.units[i]
						if x and x.model then
							pcall(S.pose, x.model, "ArmL", CFrame.new(), 0.3)
							pcall(S.pose, x.model, "ArmR", CFrame.new(), 0.3)
						end
					end
				end, "trenino frusta")
			end, "trenino conga")
		end,
	}
end
