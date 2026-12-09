-- MURO (stella C, custom): davanti a te salgono dal terreno tre muri in fila, uno dopo l'altro, tra
-- polvere e mattoni ("TUM! TUM! TUM!"). Sotto ognuno si accende la zona dove cadra' (l'avviso), poi
-- "DOMINO!": il primo muro si inclina e cade in avanti, sbatte sul secondo che cade sul terzo... Ogni
-- muro che si schianta colpisce chi c'e' sotto; l'ultimo fa "CRASH!" e sparge mattoni dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(190, 170, 140)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local brick = item.colors[1] or Color3.fromRGB(170, 80, 60)
			local cw = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
			dir = dir or S.dir(u)
			dir = Vector3.new(dir.X, 0, dir.Z)
			if dir.Magnitude < 0.01 then
				dir = Vector3.new(0, 0, -1)
			end
			dir = dir.Unit
			local h = 6 * math.clamp(item.size or 1, 0.8, 1.6)
			local n = math.clamp(2 + (item.count or 1), 3, 4)
			local gap = h * 0.85
			rec.life = 4.5 + n * 0.5
			rec.expires = G.now() + rec.life

			local walls, bases = {}, {}
			local start = S.ground(spot)
			-- 1) salgono uno dopo l'altro
			for i = 1, n do
				local at = S.ground(start + dir * ((i - 1) * gap))
				bases[i] = S.face(at, dir)
				S.seq({
					{ (i - 1) * 0.25, function()
						if not S.alive(rec) then
							return
						end
						local w = S.model(item, { height = h })
						walls[i] = w
						S.remove(w, rec.life + 1)
						S.fx("uproot", { pos = at, r = 3 })
						S.anim(0.35, function(a)
							if w.Parent then
								S.place(w, bases[i] - UP * h * (1 - S.ease.back(a)))
							end
						end)
						S.say(at + UP * (h + 1), "TUM!", DUST, 0.5)
					end },
				})
			end

			-- 2) le zone dove cadranno (avviso lungo per tutta la catena)
			local t0 = 0.4 + n * 0.25
			S.seq({
				{ t0, function()
					if not S.alive(rec) then
						return
					end
					for i = 1, n do
						S.warn(S.ground(start + dir * ((i - 1) * gap + h * 0.6)), h * 0.55, 0.9 + (i - 1) * 0.45, cw)
					end
					if walls[1] then
						S.say(walls[1], "DOMINO!", Color3.new(1, 1, 1), 1)
						S.show("bubble", walls[1], { tx = "OCCHIO!", c = brick })
					end
				end },
			})

			-- 3) cadono in catena
			local function fall(i)
				local w = walls[i]
				if not (S.alive(rec) and u and u.alive and w and w.Parent) then
					return
				end
				local base = bases[i]
				local hinge = CFrame.new(0, 0, -0.6)
				S.anim(0.45, function(a)
					if w.Parent then
						local ang = (math.pi / 2) * a * a
						S.place(w, base * hinge * CFrame.Angles(-ang, 0, 0) * hinge:Inverse())
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local land = S.ground(start + dir * ((i - 1) * gap + h * 0.6))
					S.fx("thud", { pos = land, r = h * 0.5 })
					S.fx("poof", { pos = land, r = h * 0.5, c = DUST })
					S.shake(land, 1 + i * 0.3)
					S.hit(u, land, h * 0.55, 7 * k, { knock = 25, fx = item.fx, bag = rec })
					if i < n then
						fall(i + 1)
					else
						S.fx("crater", { pos = land, r = h * 0.5 })
						S.show("label", land + UP * 3, { tx = "CRASH!", c = brick })
						S.show("props", land + UP * 1.5, { mode = "cube", c = brick, n = 14, size = 0.6 })
						S.hit(u, land, h * 0.8, 5 * k, { knock = 55, up = 25, fx = item.fx, bag = rec })
						-- 4) i muri si sbriciolano
						for j = 1, n do
							if walls[j] and walls[j].Parent then
								S.fade(walls[j], 0.8)
							end
						end
					end
				end)
			end
			S.seq({
				{ t0 + 0.9, function()
					fall(1)
				end },
			})
		end,
	}
end
