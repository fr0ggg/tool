-- SUPERMERCATO (stella F, dal cielo): alle spalle del nemico spunta dal pavimento uno scaffale del
-- supermercato pieno di scatoloni, col cartello "OFFERTA!". Traballa avanti e indietro (il cerchio a terra
-- e' l'avviso: e' li' che cadra'), poi crolla di faccia: "SBAM!". Chi c'e' sotto resta stordito e dallo
-- scaffale schizzano fuori tre barattoli che rotolano a ventaglio travolgendo chi incontrano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 145, 95)
	local SHELF = Color3.fromRGB(200, 40, 40)
	local CAN = Color3.fromRGB(200, 205, 215)

	local function shelf(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 60))
		local e = S.enemy(u, 70)
		local tp = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
		local dir = G.flatDir(G.pos(u), tp)
		local H = math.clamp(8 * (item.size or 1), 7, 12)
		local base = S.ground(tp + dir * 3)
		-- cardine sul bordo a terra: lo scaffale guarda verso di te e cade in avanti
		local hinge = CFrame.lookAt(base, base - dir)
		local mid = S.ground(base - dir * (H * 0.5))
		local pieces = {}
		local function add(size, off, col, mat)
			pieces[#pieces + 1] = { p = S.part({ size = size, color = col, mat = mat, life = 4.5 }), off = off }
		end
		add(Vector3.new(0.4, H, 2), CFrame.new(-2.6, H / 2, 0), item.colors[2] or SHELF, "Metal")
		add(Vector3.new(0.4, H, 2), CFrame.new(2.6, H / 2, 0), item.colors[2] or SHELF, "Metal")
		for j = 1, 3 do
			local y = H * j / 3.4
			add(Vector3.new(5, 0.25, 2), CFrame.new(0, y, 0), item.colors[2] or SHELF, "Metal")
			add(Vector3.new(1.6, 1.3, 1.4), CFrame.new(-1.3, y + 0.8, 0), item.colors[1] or CARD, nil)
			add(Vector3.new(1.4, 1.1, 1.4), CFrame.new(1.2, y + 0.7, 0), (j % 2 == 0) and CAN or (item.colors[1] or CARD), nil)
		end
		add(Vector3.new(3.2, 1.2, 0.2), CFrame.new(0, H + 0.8, 0), Color3.fromRGB(255, 230, 40), "Neon")
		local sign = pieces[#pieces].p
		local function put(cf)
			for i = 1, #pieces do
				local pc = pieces[i]
				if pc.p.Parent then
					pc.p.CFrame = cf * pc.off
				end
			end
		end
		put(hinge * CFrame.new(0, -H, 0))
		S.fx("uproot", { pos = base, r = 4 })
		-- sale dal pavimento (0,5 s), poi traballa, poi crolla
		S.anim(0.5, function(a)
			put(hinge * CFrame.new(0, -H * (1 - S.ease.out(a)), 0))
		end)
		S.warn(mid, H * 0.5 + 1, 1.3, c)
		S.seq({
			{ 0.45, function()
				S.say(sign, "OFFERTA!", Color3.fromRGB(255, 60, 60), 1)
				S.anim(0.6, function(a)
					put(hinge * CFrame.Angles(math.rad(8) * math.sin(a * math.pi * 4), 0, 0))
				end)
			end },
			{ 1.05, function()
				S.anim(0.25, function(a)
					put(hinge * CFrame.Angles(-(math.pi / 2) * a * a, 0, 0))
				end)
			end },
			{ 1.3, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", mid + UP * 5, { tx = "SBAM!", c = c, size = 1.4 })
				S.shake(mid, 1.2)
				S.show("props", mid + UP, { c = item.colors[1] or CARD, n = 8, mode = "cube" })
				S.hit(u, mid, H * 0.5 + 1, 12 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = rec })
				-- tre barattoli rotolano fuori a ventaglio
				local from = S.ground(base - dir * H)
				local seen = {}
				for s = -1, 1 do
					local d = (dir * -1 * math.cos(s * 0.55) + Vector3.new(-dir.Z, 0, dir.X) * math.sin(s * 0.55)).Unit
					local can = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = CAN, mat = "Metal", life = 1.6 })
					local last = from + UP * 0.6
					S.anim(1, function(a)
						if not can.Parent then
							return
						end
						local p = from + d * (12 * a) + UP * 0.6
						can.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 14, 0, 0)
						if u.alive then
							S.sweep(u, last, p, 1.2, 4 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
						end
						last = p
					end, function()
						S.fade(can, 0.3)
					end)
				end
				for i = 1, #pieces do
					S.fade(pieces[i].p, 1.6)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			S.seq({ { 0.2, function()
				shelf(rec)
			end } })
		end,
	}
end
