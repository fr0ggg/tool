-- ALFABETO (stella K, summon): i sei cubetti con le lettere saltano addosso come sempre. Ogni tanto il
-- cubetto A grida "A-B-C... SCATOLA!": ogni cubetto lancia la sua faccia colorata (A, B, C, D, E, F) e le
-- sei facce volano attorno al nemico (il cerchio avvisa) e si incastrano in un CUBONE che lo chiude dentro.
-- Lui resta li' a fare lo spelling al buio... finche' la scatola scoppia come un fiore: "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LETTERS = { "A", "B", "C", "D", "E", "F" }
	local PAL = { Color3.fromRGB(230, 60, 60), Color3.fromRGB(60, 110, 230), Color3.fromRGB(250, 205, 50) }

	local function scatola(me, t, rec)
		if rec.aBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.aBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or PAL[3])
		local P = S.ground(G.pos(t))
		local crew = {}
		for _, h in ipairs(rec.units or {}) do
			if h.alive and h.model and h.model.Parent then
				crew[#crew + 1] = h
				S.hold(h, 2.6)
			end
		end
		S.say(me.model, "A-B-C... SCATOLA!", c, 0.9)
		S.warn(P, 3.2, 1.05, c)
		local R = 2.4
		-- le sei facce: centro relativo e misura
		local faces = {
			{ Vector3.new(R, R, 0), Vector3.new(0.4, 2 * R, 2 * R) },
			{ Vector3.new(-R, R, 0), Vector3.new(0.4, 2 * R, 2 * R) },
			{ Vector3.new(0, R, R), Vector3.new(2 * R, 2 * R, 0.4) },
			{ Vector3.new(0, R, -R), Vector3.new(2 * R, 2 * R, 0.4) },
			{ Vector3.new(0, 2 * R, 0), Vector3.new(2 * R, 0.4, 2 * R) },
			{ Vector3.new(0, 0.2, 0), Vector3.new(2 * R, 0.4, 2 * R) },
		}
		local panels = {}
		for i = 1, 6 do
			local src = crew[((i - 1) % math.max(1, #crew)) + 1] or me
			local from = (src.pos or G.pos(me)) + UP * 1.5
			local to = P + faces[i][1]
			local col = item.colors[((i - 1) % 3) + 1] or PAL[((i - 1) % 3) + 1]
			local p = S.part({ size = faces[i][2] * 0.3, color = col, mat = "SmoothPlastic", life = 3, cf = CFrame.new(from) })
			panels[i] = { p = p, to = to, size = faces[i][2], off = faces[i][1] }
			G.after(0.08 * i, function()
				if not p.Parent then
					return
				end
				S.say(p, LETTERS[i], col, 0.5)
				S.anim(0.45, function(a)
					if p.Parent then
						p.Size = faces[i][2] * (0.3 + 0.7 * a)
						p.CFrame = CFrame.new(from:Lerp(to, a) + UP * (5 * a * (1 - a) * 4))
					end
				end)
			end, "alfabeto faccia")
		end
		S.seq({
			{ 1.05, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCATOLA!", c = c, size = 1.1 })
				S.show("glyphs", P + UP * 6, { tx = "ABCDEF", c = c, n = 8, mode = "spin" })
				S.hit(me, P, 3.2, 4 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				S.warn(P, 5.5, 0.85, c)
			end },
			{ 1.4, function()
				for i = 1, 6 do
					local pn = panels[i]
					S.anim(0.12, function(a)
						if pn.p.Parent then
							pn.p.CFrame = CFrame.new(pn.to + UP * (0.4 * math.sin(a * math.pi)))
						end
					end)
				end
			end },
			{ 1.9, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 8, { tx = "POP!", c = c, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = PAL[1], c2 = PAL[2], n = 14 })
				S.hit(me, P, 5.5, 7 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
				for i = 1, 6 do
					local pn = panels[i]
					if pn.p.Parent then
						local out = Vector3.new(pn.off.X, 0, pn.off.Z)
						if out.Magnitude < 0.1 then
							out = Vector3.new(math.cos(i), 0, math.sin(i))
						end
						local to = pn.to + out.Unit * 6 + UP * (i == 5 and 6 or 1)
						local from = pn.to
						S.anim(0.4, function(a)
							if pn.p.Parent then
								pn.p.CFrame = CFrame.new(from:Lerp(to, S.ease.out(a))) * CFrame.Angles(a * 2, 0, a * 1.5)
							end
						end)
						S.fade(pn.p, 0.6)
					end
				end
			end },
			{ 2.6, function()
				rec.aBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.aN = (rec.aN or 0) + 1
			if rec.aN ~= 1 then
				return
			end
			u.special = {
				every = 9,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return scatola(me, t, rec)
				end,
			}
		end,
	}
end
