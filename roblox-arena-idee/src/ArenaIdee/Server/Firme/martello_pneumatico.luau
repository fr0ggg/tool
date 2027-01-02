-- MARTELLO PNEUMATICO (stella G, aura): il terreno che trema attorno a te resta. In piu' il martello ti
-- scappa di mano e parte da solo a SALTELLI verso il nemico, come un canguro impazzito: "TA-TA-TA!".
-- Prima di ogni salto vibra sul posto e dove atterrera' si accende un cerchio. Ogni atterraggio fa una
-- piccola scossa; il terzo salto e' il piu' alto e si pianta sul nemico: "TATATATATA!", e lo fa ballare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 200, 30)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function hops(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cy = item.colors[1] or YELLOW
		local cw = G.fxColor(item.fx, Color3.fromRGB(255, 150, 40))
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		-- il martello: corpo giallo, manubrio nero, punta d'acciaio
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.1, 1.1), color = cy, life = 3.4 })
		local bar = S.part({ size = Vector3.new(2.4, 0.3, 0.3), color = BLACK, life = 3.4 })
		local bit = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.35, 0.35), color = STEEL, mat = "Metal", life = 3.4 })
		local at = G.pos(u) + S.dir(u, ps.aim) * 2
		local jitter, cf = 0, nil
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local p = cf or CFrame.new(S.ground(at) + UP * 1.8)
			local j = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * jitter
			local up = p * CFrame.new(j) * CFrame.Angles(0, 0, math.pi / 2)
			body.CFrame = up
			bit.CFrame = up * CFrame.new(-1.75, 0, 0)
			bar.CFrame = p * CFrame.new(j + UP * 1.2)
			return t < 3.3
		end, 3.6)
		S.say(body, "TA-TA-TA!", cy, 0.6)
		local function hop(i, last)
			if not (u.alive and body.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			local goal = e and G.pos(e) or (at + S.dir(u, ps.aim) * 12)
			local left = 4 - i
			local to = S.ground(at + (goal - at) * (1 / left))
			local R = (last and 5 or 3.5) * sz
			S.warn(to, R, 0.6, cw)
			jitter = 0.35
			S.seq({
				{ 0.25, function()
					jitter = 0
					local from = S.ground(at) + UP * 1.8
					local arc = last and 9 or 4
					S.anim(0.35, function(a)
						cf = CFrame.new(from:Lerp(to + UP * 1.8, a) + UP * (arc * 4 * a * (1 - a))) * CFrame.Angles(a * math.pi * 2 * (last and 1 or 0), 0, 0)
					end)
				end },
				{ 0.6, function()
					at = to
					cf = nil
					if not u.alive then
						return
					end
					S.fx("quake", { pos = to, r = R })
					if last then
						jitter = 0.5
						S.show("label", to + UP * 5, { tx = "TATATATATA!", c = cy, size = 1.1 })
						local _, list = S.hit(u, to, R, 10 * k, { knock = 10, up = 15, stun = 0.6, fx = item.fx, bag = bag })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.2, 1, u)
							S.show("bubble", list[j].u, { tx = "MI TREMANO I PIEDI!", c = cy })
						end
						G.after(0.6, function()
							jitter = 0
							S.fx("crater", { pos = to, r = R * 0.6 })
							S.show("smoke", to, { c = STEEL, n = 6 })
							S.fade(body, 0.3)
							S.fade(bar, 0.3)
							S.fade(bit, 0.3)
						end, "pneumatico")
					else
						S.show("label", to + UP * 3, { tx = "TA!", c = cy, size = 0.6 })
						S.hit(u, to, R, 4 * k, { knock = 8, fx = item.fx, bag = bag })
					end
				end },
			})
		end
		S.seq({
			{ 0.2, function()
				hop(1, false)
			end },
			{ 0.95, function()
				hop(2, false)
			end },
			{ 1.7, function()
				hop(3, true)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hops(ps, item)
		end,
	}
end
