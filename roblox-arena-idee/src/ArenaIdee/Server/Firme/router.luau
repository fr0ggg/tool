-- ROUTER (stella L, build): la scatoletta con le lucine verdi e le onde che fulminano resta. In piu' accanto
-- a te compare un ROUTER gigante con tre antenne: dal retro schizzano fuori tre CAVI che strisciano per terra
-- come serpenti e si attaccano attorno al nemico, "CLIC! CLIC! CLIC!" (il cerchio avvisa). Lungo i cavi
-- corrono tre pacchetti di luce, "PING...", e quando arrivano tutti insieme le tre spine si fulminano a
-- vicenda: "ZAP! CONNESSO!" e chi sta in mezzo resta stordito. Poi i cavi si ritirano: "RIAVVIO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local GREEN = Color3.fromRGB(70, 255, 120)
	local CABLE = { Color3.fromRGB(70, 140, 255), Color3.fromRGB(255, 200, 60), Color3.fromRGB(240, 80, 80) }
	local SEG = 3

	local function stick(p, a, b, w)
		p.Size = Vector3.new(w, w, math.max(0.1, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cG)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local Rg = S.ground(G.pos(u) + d * 3 + side * 3)
				local rcf = S.face(Rg + UP * 0.6, d)
				S.part({ size = Vector3.new(3.6, 1, 2.4), color = cB, life = L, cf = rcf })
				local leds = {}
				for i = 1, 3 do
					S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.25, 0.25), color = cB, life = L, cf = rcf * CFrame.new(-1.3 + (i - 1) * 1.3, 1.6, 1) * CFrame.Angles(0, 0, math.pi / 2 + (i - 2) * 0.3) })
					leds[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = cG, neon = true, life = L, cf = rcf * CFrame.new(-0.8 + (i - 1) * 0.8, 0.2, -1.22) })
				end
				-- tre cavi verso tre punti attorno al nemico
				local cables = {}
				for i = 1, 3 do
					local ang = (i - 1) * math.pi * 2 / 3
					local plugAt = P + (d * math.cos(ang) + side * math.sin(ang)) * 3.4
					local cb = { segs = {}, pts = {}, plug = S.part({ size = Vector3.new(0.7, 0.9, 0.7), color = CABLE[i], life = L }) }
					local from = Rg + UP * 0.3 + side * ((i - 2) * 0.6)
					for j = 0, SEG do
						local t = j / SEG
						local wig = (j > 0 and j < SEG) and math.sin(t * math.pi * 2 + i) * 1.6 or 0
						cb.pts[j] = from:Lerp(plugAt, t) + side * wig + UP * 0.3
					end
					for j = 1, SEG do
						cb.segs[j] = S.part({ size = Vector3.new(0.3, 0.3, 0.3), color = CABLE[i], life = L })
					end
					cables[i] = cb
				end
				local st = { grow = 0 }
				S.loop(function()
					if not cables[1].plug.Parent then
						return false
					end
					for i = 1, 3 do
						local cb = cables[i]
						local reach = st.grow * SEG
						local tipPos = cb.pts[0]
						for j = 1, SEG do
							local f = math.clamp(reach - (j - 1), 0, 1)
							local a, b = cb.pts[j - 1], cb.pts[j - 1]:Lerp(cb.pts[j], f)
							stick(cb.segs[j], a, b, 0.3)
							cb.segs[j].Transparency = (f > 0) and 0 or 1
							if f > 0 then
								tipPos = b
							end
						end
						cb.plug.CFrame = CFrame.new(tipPos + UP * 0.3)
					end
					return S.alive(rec)
				end, L)
				S.say(rcf.Position + UP * 4, "CAVI FUORI!", cG, 0.6)
				S.anim(0.5, function(a)
					st.grow = S.ease.out(a)
				end, function()
					S.show("label", P + UP * 5, { tx = "CLIC! CLIC! CLIC!", c = cG, size = 0.9 })
				end)
				S.warn(P, 3.6, 1.15, c)
				S.seq({
					{ 0.5, function()
						S.say(rcf.Position + UP * 4, "PING...", cG, 0.6)
						for i = 1, 3 do
							local cb = cables[i]
							local dot = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 0.8 })
							S.anim(0.6, function(a)
								local x = a * SEG
								local j = math.min(SEG, math.floor(x) + 1)
								dot.CFrame = CFrame.new(cb.pts[j - 1]:Lerp(cb.pts[j], x - (j - 1)) + UP * 0.2)
							end, function()
								S.remove(dot)
							end)
						end
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							local a = cables[i].pts[SEG] + UP * 0.6
							local b = cables[(i % 3) + 1].pts[SEG] + UP * 0.6
							S.fx("bolt", { c = c, from = a, to = b })
						end
						S.show("label", P + UP * 6, { tx = "ZAP! CONNESSO!", c = c, size = 1.3 })
						S.hit(u, P, 3.6, 10 * k, { knock = 10, up = 8, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.7, function()
						S.say(rcf.Position + UP * 4, "RIAVVIO...", cG, 0.8)
						S.anim(0.5, function(a)
							st.grow = 1 - a
							for i = 1, 3 do
								leds[i].Transparency = (math.floor(a * 8 + i) % 2 == 0) and 0 or 0.8
							end
						end)
					end },
				})
			end, "router")
		end,
	}
end
