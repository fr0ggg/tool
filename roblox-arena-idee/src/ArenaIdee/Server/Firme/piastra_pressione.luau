-- PIASTRA A PRESSIONE (stella T, trap): le mattonelle trappola che fanno "click" restano. In piu' una piastra
-- di pietra scivola sotto i piedi del nemico: "CLICK.". Silenzio... "...ROTTA?". Poi ai quattro angoli
-- schizzano su quattro paletti e da terra si alza una RETE DA TRAPPOLA (il cerchio e' l'avviso): gli angoli si
-- chiudono sopra di lui come un sacco, "PRESO!", e la rete lo tira su dondolando. Poi un altro "CLICK!": la
-- corda si sgancia e il sacco ricade giu', "TUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 150, 145)
	local DARK = Color3.fromRGB(95, 95, 92)
	local ROPE = Color3.fromRGB(190, 160, 100)
	local WOOD = Color3.fromRGB(120, 85, 50)
	local R = 2.6

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		local up = (math.abs(v.Unit.Y) > 0.95) and Vector3.new(1, 0, 0) or UP
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, up)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or STONE
				local cD = item.colors[2] or DARK
				local c = G.fxColor(item.fx, cS)
				local L = 4
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local plate = S.part({ size = Vector3.new(3, 0.3, 3), color = cS, mat = "Slate", life = L })
				local corners = { P + (d + side) * R, P + (d - side) * R, P + (-d - side) * R, P + (-d + side) * R }
				local stakes, strands = {}, {}
				for i = 1, 4 do
					stakes[i] = S.part({ size = Vector3.new(0.4, 2.4, 0.4), color = WOOD, mat = "Wood", transp = 1, life = L })
				end
				for i = 1, 12 do
					strands[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = ROPE, mat = "Fabric", transp = 1, life = L })
				end
				local hoist = S.part({ size = Vector3.new(0.18, 0.18, 1), color = ROPE, mat = "Fabric", transp = 1, life = L })
				-- slide = la piastra arriva, sink = piastra premuta, stk = paletti fuori, close = rete chiusa,
				-- lift = sacco sollevato
				local st = { slide = 0, sink = 0, stk = 0, close = 0, lift = 0, net = false, on = true }
				local from = S.ground(G.pos(u)) + d * 2
				S.loop(function(dt, t)
					if not (st.on and plate.Parent) then
						return false
					end
					local pp = from:Lerp(P, S.ease.out(st.slide))
					plate.CFrame = CFrame.lookAt(pp + UP * (0.15 - 0.12 * st.sink), pp + UP * (0.15 - 0.12 * st.sink) + d)
					for i = 1, 4 do
						stakes[i].Transparency = (st.stk > 0) and 0 or 1
						stakes[i].CFrame = CFrame.new(corners[i] + UP * (-1.2 + 2.4 * st.stk))
					end
					if not st.net then
						return true
					end
					local sway = side * math.sin(t * 4) * 0.8 * st.lift
					local bot = P + UP * (0.3 + 4 * st.lift) + sway
					local apex = P + UP * (5 + 4 * st.lift) + sway
					local top = {}
					local mid = {}
					for i = 1, 4 do
						local ground = corners[i] + UP * 0.3
						local closed = apex + (corners[i] - P) * 0.12
						top[i] = ground:Lerp(closed, st.close)
						if st.lift > 0 then
							top[i] = closed
						end
						mid[i] = bot:Lerp(top[i], 0.5) + (corners[i] - P).Unit * 0.9 * st.close
					end
					for i = 1, 4 do
						local j = (i % 4) + 1
						rod(strands[i], bot, mid[i], 0.12)
						rod(strands[4 + i], mid[i], top[i], 0.12)
						rod(strands[8 + i], mid[i], mid[j], 0.12)
					end
					for i = 1, 12 do
						strands[i].Transparency = 0
					end
					if st.close > 0.9 then
						hoist.Transparency = 0
						rod(hoist, apex, P + UP * 16, 0.18)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.slide = a
				end)
				S.seq({
					{ 0.45, function()
						S.anim(0.1, function(a)
							st.sink = a
						end)
						S.show("label", P + UP * 4, { tx = "CLICK.", c = cS, size = 0.7 })
					end },
					{ 0.85, function()
						S.say(P + UP * 5, "...ROTTA?", cD, 0.6)
					end },
					{ 1.1, function()
						S.warn(P, 3.5, 0.85, c)
						st.net = true
						S.anim(0.2, function(a)
							st.stk = S.ease.back(a)
						end)
					end },
					{ 1.35, function()
						S.anim(0.45, function(a)
							st.close = S.ease.out(a)
						end)
					end },
					{ 1.6, function()
						S.warn(P, 3.5, 0.9, c)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PRESO!", c = ROPE, size = 1.1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.lift = S.ease.out(a)
						end)
					end },
					{ 2.35, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.5, 2 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
						end
					end },
					{ 2.55, function()
						S.show("label", P + UP * 11, { tx = "CLICK!", c = cS, size = 0.9 })
						S.warn(P, 4, 0.7, c)
					end },
					{ 3.05, function()
						hoist.Transparency = 1
						S.anim(0.18, function(a)
							st.lift = 1 - a * a
							st.close = 1 - 0.4 * a
						end)
					end },
					{ 3.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TUM!", c = cD, size = 1.3 })
						S.fx("thud", { pos = P, r = 4 })
						S.shake(P, 0.3)
						S.hit(u, P, 4, 8 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 3.55, function()
						st.on = false
						S.fade(plate, 0.3)
						S.fade(hoist, 0.2)
						for i = 1, 4 do
							S.fade(stakes[i], 0.3)
						end
						for i = 1, 12 do
							S.fade(strands[i], 0.3)
						end
					end },
				})
			end, "piastra_pressione")
		end,
	}
end
