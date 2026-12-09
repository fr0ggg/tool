-- CAPRICCIO (stella I, aura): ti butti a terra scalciando come sempre. In piu' sopra di te si riempie la
-- barra della STIZZA e ti esce il fumo dalle orecchie: pesti i piedi tre volte, "NO!" "NO!" "NOOO!", e
-- ogni pestone manda una crepa a zig-zag dritta verso il nemico (prima si accende la riga per terra).
-- A barra piena scoppia la scenata: "LO VOGLIOOO!", e un'onda rossa tutt'attorno spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRACK = Color3.fromRGB(60, 40, 35)
	local SEG = 6

	local function tantrum(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local red = item.colors[1] or Color3.fromRGB(230, 50, 40)
		local orange = item.colors[2] or Color3.fromRGB(255, 140, 40)
		local c = G.fxColor(item.fx, red)
		S.show("meter", u.model, { tx = "STIZZA", c = red, c2 = orange, dur = 2.2 })
		S.show("smoke", u.model, { c = Color3.fromRGB(240, 240, 240), n = 6 })
		local words = { "NO!", "NO!", "NOOO!" }
		for n = 1, 3 do
			local t0 = 0.05 + (n - 1) * 0.6
			local key = {}
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					local e = S.enemy(u, 40)
					local A = S.ground(G.pos(u))
					local P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 14))
					local d = G.flatDir(A, P)
					if d.Magnitude < 0.5 then
						d = S.dir(u, ps.aim)
					end
					local len = math.clamp((P - A).Magnitude + 3, 8, 24)
					key.A, key.d, key.len = A, d, len
					S.part({ size = Vector3.new(2.6, 0.1, len), color = c, neon = true, transp = 0.5, life = 0.6,
						cf = S.face(A + d * (len / 2) + UP * 0.1, d) })
					S.warn(P, 2.5, 0.6, c)
				end },
				{ t0 + 0.6, function()
					if not (key.A and u.alive) then
						return
					end
					local A, d, len = key.A, key.d, key.len
					local side = Vector3.new(-d.Z, 0, d.X)
					S.say(u.model, words[n], orange, 0.4)
					S.fx("thud", { pos = A, r = 3 })
					-- la crepa a zig-zag che corre verso il nemico
					local prevP = A
					for j = 1, SEG do
						local p = A + d * (len * j / SEG) + side * ((j % 2 == 0) and -0.9 or 0.9)
						local mid = (prevP + p) / 2
						local seg = S.part({ size = Vector3.new(0.6, 0.15, (p - prevP).Magnitude + 0.3), color = CRACK, life = 1.2,
							cf = CFrame.lookAt(mid + UP * 0.08, p + UP * 0.08), transp = 1 })
						G.after(j * 0.03, function()
							if seg.Parent then
								seg.Transparency = 0
								S.fade(seg, 0.8)
							end
						end, "capriccio")
						prevP = p
					end
					S.line(u, A, A + d * len, 2.6, 3 * k, { knock = 10, up = 10, fx = item.fx, bag = bag })
				end },
			})
		end
		-- barra piena: la scenata (centro fissato quando compare l'avviso)
		local key3 = {}
		S.seq({
			{ 1.85, function()
				if not u.alive then
					return
				end
				key3.A = S.ground(G.pos(u))
				S.warn(key3.A, 9, 0.75, red)
				S.show("tint", u.model, { c = red, dur = 0.8 })
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				local A = key3.A or S.ground(G.pos(u))
				S.show("label", A + UP * 8, { tx = "LO VOGLIOOO!", c = red, size = 1.4 })
				S.show("ring", A, { c = orange, r = 9 })
				S.fx("nova", { c = red, pos = A + UP, r = 9 })
				S.shake(A, 0.8)
				S.hit(u, A, 9, 6 * k, { knock = 36, up = 10, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tantrum(ps, item)
		end,
	}
end
