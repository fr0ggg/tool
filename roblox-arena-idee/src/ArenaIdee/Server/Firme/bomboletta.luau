-- BOMBOLETTA SPRAY (stella E, arma): al posto del raggio normale scuoti la bomboletta ("CLIC CLAC
-- CLIC!") mentre per terra si accende la corsia verso la mira (l'avviso). Poi "PSSSHHT!": un getto di
-- gocce di vernice vola lungo la corsia e chi lo prende in faccia si colora tutto ("SPLAT!") e resta
-- confuso per 2 s. Per terra restano scarabocchi a zig-zag: dopo un attimo diventano scivolosi e chi
-- ci passa sopra slitta di lato ("SCIVOLA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAINT = Color3.fromRGB(120, 255, 70)

	local function spray(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PAINT)
		local c2 = Color3.fromRGB(255, 80, 200)
		local from = G.pos(u)
		local aimP = (ps.aim and typeof(ps.aim.pos) == "Vector3") and ps.aim.pos or (from + S.dir(u) * 20)
		local d = G.flatDir(from, aimP)
		local side = Vector3.new(-d.Z, 0, d.X)
		local range = math.clamp(((item.p and item.p.range) or 20) * math.sqrt(item.size or 1), 14, 30)
		local A = S.ground(from + d * 1.5)
		local B = S.ground(from + d * range)
		S.say(u.model, "CLIC CLAC CLIC!", Color3.new(1, 1, 1), 0.6)
		S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 3 })
		S.warn(B, 3, 0.6, c)
		G.after(0.6, function()
			if not (u.alive and ps.weapon == w) then
				return
			end
			S.say(u.model, "PSSSHHT!", c, 0.6)
			local seen = {}
			local last = from + UP * 1.5
			local marks = 0
			local drops = 0
			local scribbles = {}
			S.anim(0.6, function(a)
				if not u.alive then
					return
				end
				local head = A:Lerp(B, a) + UP * 1.5
				if a * 10 >= drops + 1 then
					drops = drops + 1
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), cf = CFrame.new(head + side * math.sin(a * 30) * 0.6), color = (drops % 2 == 0) and c or c2, neon = true, life = 0.4 })
					S.fade(drop, 0.35)
				end
				local hits = S.sweep(u, last, head, 2.2, 8 * k, { knock = 12, fx = item.fx, bag = w }, seen)
				for j = 1, #hits do
					local o = hits[j]
					S.status(o, "confuse", 2, 1, u)
					S.show("tint", o, { c = c, dur = 2 })
					S.show("label", G.pos(o) + UP * 3, { tx = "SPLAT!", c = c })
				end
				last = head
				-- uno scarabocchio a zig-zag ogni tanto
				if a * 6 >= marks + 1 and marks < 6 then
					marks = marks + 1
					local at = S.ground(A:Lerp(B, a))
					local tilt = (marks % 2 == 0) and 0.7 or -0.7
					local s = S.part({ size = Vector3.new(0.6, 0.12, 3.2), cf = S.face(at + UP * 0.08, d) * CFrame.Angles(0, tilt, 0), color = (marks % 2 == 0) and c or c2, neon = true, life = 4 })
					scribbles[#scribbles + 1] = { pos = at, ready = G.now() + 0.6, part = s }
				end
			end)
			-- gli scarabocchi diventano scivolosi
			local slid = {}
			S.loop(function(dt, t)
				if t > 3.6 or not u.alive then
					return false
				end
				for i = 1, #scribbles do
					local sc = scribbles[i]
					if G.now() >= sc.ready and sc.part.Parent then
						local list = S.targets(u.team, sc.pos, 1.8)
						for j = 1, #list do
							local o = list[j].u
							if not slid[o] then
								slid[o] = true
								local dir = (j % 2 == 0) and side or -side
								S.hitOne(u, o, 3 * k, { knock = 0, fx = item.fx, bag = w })
								G.knock(o, dir * 55 + d * 20 + UP * 10)
								S.say(o.model, "SCIVOLA!", c2, 0.8)
								S.show("glyphs", o, { tx = "~", c = c, n = 5, mode = "spin" })
							end
						end
					end
				end
				return true
			end, 4)
		end, "spruzzo")
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) then
				return false
			end
			spray(ps, item, w)
			return true
		end,
	}
end
