-- CRASH (stella F, colpo dal cielo): sopra il nemico scende una gigantesca freccia del mouse e attorno a lui
-- si accende a terra la rotellina del caricamento, che gira e gira ("CARICAMENTO..."). La freccia fa doppio
-- clic, "CLICK! CLICK!": il nemico va in lag e rallenta. Poi la freccia trascina un monitor sopra di lui e
-- lo molla: "CRASH!". Il monitor resta a terra con scritto "NON RISPONDE" finche' non si sbriciola in pixel.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.new(1, 1, 1)
	local BLACK = Color3.fromRGB(25, 25, 30)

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
			local k = S.mul(item)
			local cb = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(40, 90, 230))
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local at = S.ground(e and G.pos(e) or (spot or S.front(u, 16)))
				local face = G.flatDir(at, G.pos(u))
				-- la freccia del mouse: punta (cuneo) e gambo, con il bordo nero
				local tip = S.part({ shape = "Wedge", size = Vector3.new(0.6, 4, 3), color = WHITE, life = 2.4 })
				local stem = S.part({ size = Vector3.new(0.6, 2.4, 1), color = WHITE, life = 2.4 })
				local edge = S.part({ shape = "Wedge", size = Vector3.new(0.4, 4.4, 3.4), color = BLACK, life = 2.4 })
				local cy = 26
				local function drawCursor(extra)
					local p = at + UP * (cy + (extra or 0))
					local cf = CFrame.lookAt(p, p + Vector3.new(-face.Z, 0, face.X)) * CFrame.Angles(0, 0, 0.5)
					tip.CFrame = cf * CFrame.new(0, 2, 0) * CFrame.Angles(math.pi, 0, 0)
					edge.CFrame = cf * CFrame.new(0.15, 2, 0) * CFrame.Angles(math.pi, 0, 0)
					stem.CFrame = cf * CFrame.new(0, 4.6, 0.4)
				end
				drawCursor()
				S.anim(0.4, function(a)
					cy = 26 - 16 * S.ease.out(a)
					drawCursor()
				end)
				-- la rotellina del caricamento: 8 palline che si accendono in giro
				local dots = {}
				for i = 1, 8 do
					local a = i * math.pi / 4
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(at + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.6), color = cb, neon = true, life = 3.9 })
				end
				S.loop(function(dt, t)
					if t > 3.6 or not S.alive(rec) then
						return false
					end
					local head = math.floor(t * 10) % 8
					for i = 1, 8 do
						local lag = (head - i) % 8
						if dots[i].Parent then
							dots[i].Transparency = math.min(0.9, lag * 0.13)
						end
					end
					return true
				end, 3.8)
				S.warn(at, R, 1.45, cb)
				S.show("meter", at, { tx = "CARICAMENTO", c = cb, dur = 1.4 })
				local monitor
				S.seq({
					{ 0.55, function()
						S.say(at + UP * 12, "CLICK!", WHITE, 0.3)
						S.anim(0.12, function(a)
							drawCursor(-math.sin(a * math.pi))
						end)
					end },
					{ 0.75, function()
						S.say(at + UP * 13, "CLICK!", WHITE, 0.3)
						S.anim(0.12, function(a)
							drawCursor(-math.sin(a * math.pi))
						end)
						local list = S.targets(u.team, at, R)
						for i = 1, #list do
							S.status(list[i].u, "slow", 1.2, 0.5, u)
							S.show("label", list[i].u, { tx = "LAG!", c = cb })
						end
					end },
					-- la freccia trascina il monitor sopra il nemico
					{ 0.95, function()
						if not S.alive(rec) then
							return
						end
						monitor = S.model(item, { height = 4 * math.clamp(item.size or 1, 0.8, 1.5) })
						S.remove(monitor, 3.4)
						local from = at + face * 10 + UP * 9
						S.anim(0.4, function(a)
							if monitor.Parent then
								local p = from:Lerp(at + UP * 9, S.ease.inOut(a))
								S.place(monitor, S.face(p, face))
								tip.CFrame = CFrame.new(p + UP * 4.5) * CFrame.Angles(math.pi, 0, 0)
								edge.CFrame = tip.CFrame * CFrame.new(0.15, 0, 0)
								stem.CFrame = CFrame.new(p + UP * 7)
							end
						end)
					end },
					-- lo molla: CRASH!
					{ 1.4, function()
						S.remove(tip)
						S.remove(stem)
						S.remove(edge)
						if not (monitor and monitor.Parent and S.alive(rec)) then
							return
						end
						S.anim(0.25, function(a)
							if monitor.Parent then
								S.place(monitor, S.face(at + UP * 9 * (1 - a * a), face))
							end
						end, function()
							if not (monitor.Parent and S.alive(rec) and u.alive) then
								return
							end
							S.place(monitor, S.face(at, face) * CFrame.Angles(-math.pi / 2, 0, 0))
							S.show("label", at + UP * 5, { tx = "CRASH!", c = cb, size = 1.4 })
							S.show("props", at + UP, { c = cb, n = 10, mode = "cube" })
							S.shake(at, 1.2)
							S.hit(u, at, R, 15 * k, { knock = 40, up = 12, stun = 0.8, fx = item.fx, bag = rec })
							S.say(monitor, "NON RISPONDE", WHITE, 1.4)
						end)
					end },
					{ 3.3, function()
						if monitor and monitor.Parent then
							S.show("glitch", monitor, { c = cb })
							S.show("props", at + UP, { c = cb, n = 12, mode = "cube" })
							S.fade(monitor, 0.4)
						end
					end },
				})
			end, "firma crash")
		end,
	}
end
